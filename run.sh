#!/bin/bash

set -euo pipefail

# Default experiment configuration
PROCESSES=${1:-1}
MATRIX_SIZE=${2:-1000}

# Validate process count and select hosts
case "$PROCESSES" in

    1)
        HOSTS="mpi-master:1"
        ;;

    2)
        HOSTS="mpi-master:1,mpi-worker1:1"
        ;;

    4)
        HOSTS="mpi-master:1,mpi-worker1:1,mpi-worker2:1,mpi-worker3:1"
        ;;

    *)
        echo "Error: Number of processes must be 1, 2 or 4."
        exit 1
        ;;

esac

# Validate matrix size
if ! [[ "$MATRIX_SIZE" =~ ^[1-9][0-9]*$ ]]; then
    echo "Error: Matrix size must be a positive integer."
    exit 1
fi

if (( MATRIX_SIZE % PROCESSES != 0 )); then
    echo "Error: Matrix size must be divisible by process count."
    exit 1
fi

# Run MPI matrix multiplication
docker exec mpi-master mpirun \
    --allow-run-as-root \
    --host "$HOSTS" \
    -np "$PROCESSES" \
    --map-by node \
    --bind-to none \
    -x OPENBLAS_NUM_THREADS \
    -x OMP_NUM_THREADS \
    -x MKL_NUM_THREADS \
    python /app/matrix_multiplication.py "$MATRIX_SIZE"
