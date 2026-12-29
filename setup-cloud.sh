
#!/bin/bash

set -euo pipefail

# Move to project directory
cd "$(dirname "${BASH_SOURCE[0]}")"

# Cloud node configuration
NODE_NAME=${1:-}
IMAGE_NAME="cst435-mpi:cloud"
SSH_PORT=2222

# Validate node name
case "$NODE_NAME" in
    mpi-master|mpi-worker1|mpi-worker2|mpi-worker3)
        ;;
    *)
        echo "Usage: bash setup-cloud.sh <node-name>"
        echo "Valid nodes: mpi-master, mpi-worker1,"
        echo "             mpi-worker2, mpi-worker3"
        exit 1
        ;;
esac

export NODE_NAME

echo "=========================================="
echo "CST435 - Cloud MPI Environment Setup"
echo "=========================================="
echo "Node: $NODE_NAME"

# Check Docker availability
echo "[1/5] Checking Docker environment..."

if ! docker info >/dev/null 2>&1; then
    echo "Error: Docker is unavailable."
    exit 1
fi

# Build image only if it does not exist
echo "[2/5] Checking Docker image..."

if docker image inspect "$IMAGE_NAME" >/dev/null 2>&1; then
    echo "Existing Docker image found."
else
    docker compose -f compose-cloud.yaml build
fi

# Start container without unnecessary recreation
echo "[3/5] Starting MPI container..."

docker compose -f compose-cloud.yaml up \
    -d --no-build --no-recreate

# Configure SSH authentication
echo "[4/5] Configuring SSH authentication..."

if [[ "$NODE_NAME" == "mpi-master" ]]; then

    # Generate master SSH key if unavailable
    docker exec "$NODE_NAME" sh -c '
        mkdir -p /root/.ssh
        chmod 700 /root/.ssh

        if [ ! -f /root/.ssh/id_ed25519 ]; then
            ssh-keygen -t ed25519 -N "" \
                -f /root/.ssh/id_ed25519
        fi

        chmod 600 /root/.ssh/id_ed25519
    '

    echo ""
    echo "Master public key:"
    docker exec "$NODE_NAME" \
        cat /root/.ssh/id_ed25519.pub

    echo ""
    echo "Master public key fingerprint:"
    docker exec "$NODE_NAME" \
        ssh-keygen -lf /root/.ssh/id_ed25519.pub

else

    # Receive master's public key
    echo "Paste the complete master public key:"
    read -r PUBLIC_KEY

    # Validate key format
    if [[ "$PUBLIC_KEY" != ssh-ed25519\ * ]]; then
        echo "Error: Invalid ED25519 public key format."
        exit 1
    fi

    # Validate and install the public key
    printf '%s\n' "$PUBLIC_KEY" | \
    docker exec -i "$NODE_NAME" sh -c '
        set -e

        mkdir -p /root/.ssh
        chmod 700 /root/.ssh

        TEMP_KEY=$(mktemp)
        trap "rm -f \"$TEMP_KEY\"" EXIT

        cat > "$TEMP_KEY"

        ssh-keygen -lf "$TEMP_KEY"

        touch /root/.ssh/authorized_keys
        chmod 600 /root/.ssh/authorized_keys

        if ! grep -Fxq "$(cat "$TEMP_KEY")" \
            /root/.ssh/authorized_keys; then

            cat "$TEMP_KEY" >> /root/.ssh/authorized_keys

            echo "Master public key installed."
        else
            echo "Master public key already installed."
        fi
    '

fi

# Verify container environment
echo "[5/5] Verifying container environment..."

ACTUAL_HOSTNAME=$(docker exec "$NODE_NAME" hostname)

if [[ "$ACTUAL_HOSTNAME" != "$NODE_NAME" ]]; then
    echo "Error: Unexpected container hostname."
    exit 1
fi

# Wait for SSH server
docker exec "$NODE_NAME" python -c '
import socket
import time

for attempt in range(10):
    try:
        with socket.create_connection(("127.0.0.1", 2222), 3) as s:
            response = s.recv(1024).decode().strip()
            if response.startswith("SSH-"):
                print("SSH server:", response)
                break
    except OSError:
        pass

    time.sleep(2)
else:
    raise SystemExit("Error: SSH server is unavailable.")
'

echo ""
echo "Container hostname: $ACTUAL_HOSTNAME"

docker exec "$NODE_NAME" mpirun --version

echo ""
echo "SSH host fingerprint:"
docker exec "$NODE_NAME" \
    ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub

echo ""
echo "=========================================="
echo "Cloud node setup completed!"
echo "Node: $NODE_NAME"
echo "SSH port: $SSH_PORT"
echo "=========================================="

docker compose -f compose-cloud.yaml ps
