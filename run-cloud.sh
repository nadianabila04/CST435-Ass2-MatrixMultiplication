
#!/bin/bash

set -euo pipefail

# Default experiment configuration
PROCESSES=${1:-1}
MATRIX_SIZE=${2:-1000}

# Azure private IP addresses
MASTER_IP=${MASTER_IP:-10.1.0.4}
WORKER1_IP=${WORKER1_IP:-10.1.0.5}
WORKER2_IP=${WORKER2_IP:-10.1.0.6}
WORKER3_IP=${WORKER3_IP:-}

# Cloud network configuration
SSH_PORT=2222
NETWORK_INTERFACE=eth0
TIMEOUT=120

# Validate process count and select hosts
case "$PROCESSES" in

    1)
        HOSTS="${MASTER_IP}:1"
        ;;

    2)
        HOSTS="${MASTER_IP}:1,${WORKER1_IP}:1"
        ;;

    3)
        HOSTS="${MASTER_IP}:1,${WORKER1_IP}:1,${WORKER2_IP}:1"
        ;;

    4)
        if [[ -z "$WORKER3_IP" ]]; then
            echo "Error: Worker3 IP address is not configured."
            exit 1
        fi

        HOSTS="${MASTER_IP}:1,${WORKER1_IP}:1,${WORKER2_IP}:1,${WORKER3_IP}:1"
        ;;

    *)
        echo "Error: Number of processes must be 1, 2, 3 or 4."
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

# Run distributed MPI matrix multiplication
docker exec mpi-master mpirun \
    --allow-run-as-root \
    --host "$HOSTS" \
    -np "$PROCESSES" \
    --map-by node \
    --bind-to none \
    --mca plm_rsh_args "-p $SSH_PORT" \
    --mca plm_rsh_no_tree_spawn 1 \
    --mca btl_tcp_if_include "$NETWORK_INTERFACE" \
    --mca oob_tcp_if_include "$NETWORK_INTERFACE" \
    --timeout "$TIMEOUT" \
    -x OPENBLAS_NUM_THREADS \
    -x OMP_NUM_THREADS \
    -x MKL_NUM_THREADS \
    python /app/matrix_multiplication.py "$MATRIX_SIZE"
