import numpy as np
from mpi4py import MPI
import sys
import socket

# ==================================================
# 1. Initialize MPI
# ==================================================

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()

# ==================================================
# 2. Define and validate matrix size
# ==================================================

try:
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 4
except ValueError:
    if rank == 0:
        print("Error: Matrix size must be an integer.")
    sys.exit(1)

if N <= 0:
    if rank == 0:
        print("Error: Matrix size must be greater than zero.")
    sys.exit(1)

if N % size != 0:
    if rank == 0:
        print("Error: Matrix size must be divisible by the number of processes.")
    sys.exit(1)

rows_per_process = N // size

# ==================================================
# 3. Generate input matrices
# ==================================================

if rank == 0:
    rng = np.random.default_rng(42)

    A = rng.integers(1, 10, size=(N, N)).astype(np.float64)
    B = rng.integers(1, 10, size=(N, N)).astype(np.float64)

    C = np.empty((N, N), dtype=np.float64)

else:
    A = None
    B = np.empty((N, N), dtype=np.float64)
    C = None

# Allocate memory for local matrices
local_A = np.empty((rows_per_process, N), dtype=np.float64)

# ==================================================
# 4. Display experiment configuration
# ==================================================

hostname = socket.gethostname()
hostnames = comm.gather(hostname, root=0)

if rank == 0:
    print("=" * 60)
    print("DISTRIBUTED MATRIX MULTIPLICATION USING MPI")
    print("=" * 60)

    print(f"Matrix size       : {N} x {N}")
    print(f"MPI processes     : {size}")
    print(f"Rows per process  : {rows_per_process}")
    print(f"Unique hostnames  : {len(set(hostnames))}")

    print("\nProcess Distribution:")

    for process_rank, host in enumerate(hostnames):
        print(f"Rank {process_rank}: {host}")

    if N <= 8:
        print("\nMatrix A:")
        print(A)

        print("\nMatrix B:")
        print(B)

# ==================================================
# 5. Serial matrix multiplication
# ==================================================

if rank == 0:

    # Warm-up computation
    np.dot(A, B)

    # Measure serial execution time
    serial_start = MPI.Wtime()

    serial_C = np.dot(A, B)

    serial_end = MPI.Wtime()
    serial_time = serial_end - serial_start

# ==================================================
# 6. Parallel matrix multiplication
# ==================================================

# Warm-up parallel computation
comm.Scatter(A, local_A, root=0)
comm.Bcast(B, root=0)

local_C = np.dot(local_A, B)

comm.Gather(local_C, C, root=0)

# Synchronize all processes before timing
comm.Barrier()

parallel_start = MPI.Wtime()

# Distribute rows of Matrix A
comm.Scatter(A, local_A, root=0)

# Broadcast complete Matrix B
comm.Bcast(B, root=0)

# Perform local matrix multiplication
local_C = np.dot(local_A, B)

# Gather partial results
comm.Gather(local_C, C, root=0)

# Wait until all processes finish
comm.Barrier()

parallel_end = MPI.Wtime()

local_elapsed = parallel_end - parallel_start

# Use maximum execution time
parallel_time = comm.reduce(
    local_elapsed,
    op=MPI.MAX,
    root=0
)

# ==================================================
# 7. Validate correctness and calculate performance
# ==================================================

if rank == 0:

    is_correct = np.allclose(
        C,
        serial_C,
        rtol=1e-9,
        atol=1e-9
    )

    speedup = (
        serial_time / parallel_time
        if parallel_time > 0 else 0
    )

    efficiency = (speedup / size) * 100

    # Display matrices only for small inputs
    if N <= 8:
        print("\nParallel Matrix C:")
        print(C)

        print("\nSerial Matrix C:")
        print(serial_C)

    # Display performance results
    print("\n" + "=" * 60)
    print("PERFORMANCE RESULTS")
    print("=" * 60)

    print(f"Matrix size       : {N} x {N}")
    print(f"MPI processes     : {size}")
    print(f"Serial time       : {serial_time:.6f} seconds")
    print(f"Parallel time     : {parallel_time:.6f} seconds")
    print(f"Speedup           : {speedup:.4f}x")
    print(f"Efficiency        : {efficiency:.2f}%")
    print(f"Validation        : {'PASSED' if is_correct else 'FAILED'}")

    print("=" * 60)
