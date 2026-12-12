
#!/bin/bash

set -euo pipefail

echo "=========================================="
echo "CST435 - MPI Docker Environment Setup"
echo "=========================================="

# Build Docker image
echo "[1/5] Building Docker image..."
docker compose build

# Start containers
echo "[2/5] Starting MPI containers..."
docker compose up -d

# Generate SSH key if it does not exist
echo "[3/5] Preparing SSH authentication..."

docker exec mpi-master sh -c '
    mkdir -p /root/.ssh
    chmod 700 /root/.ssh

    if [ ! -f /root/.ssh/id_ed25519 ]; then
        ssh-keygen -t ed25519 -N "" \
            -f /root/.ssh/id_ed25519
    fi
'

# Distribute public key
echo "[4/5] Distributing SSH public key..."

for worker in mpi-worker1 mpi-worker2 mpi-worker3; do

    docker exec mpi-master cat /root/.ssh/id_ed25519.pub | \
    docker exec -i "$worker" sh -c '
        mkdir -p /root/.ssh
        chmod 700 /root/.ssh
        cat > /root/.ssh/authorized_keys
        chmod 600 /root/.ssh/authorized_keys
    '

done

# Verify SSH connectivity
echo "[5/5] Testing SSH connections..."

for worker in mpi-worker1 mpi-worker2 mpi-worker3; do

    docker exec mpi-master ssh-keygen \
        -R "$worker" >/dev/null 2>&1 || true

    connected=false

    for attempt in {1..10}; do
        if docker exec mpi-master ssh \
            -o StrictHostKeyChecking=accept-new \
            -o BatchMode=yes \
            -o ConnectTimeout=3 \
            "$worker" hostname; then

            connected=true
            break
        fi

        sleep 2
    done

    if [ "$connected" != "true" ]; then
        echo "Error: Cannot connect to $worker"
        exit 1
    fi

done

echo "=========================================="
echo "MPI environment setup completed!"
echo "=========================================="

docker compose ps
