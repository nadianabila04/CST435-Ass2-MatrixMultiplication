#!/bin/bash

set -e

# Default SSH port for local Docker deployment
SSH_PORT=${SSH_PORT:-22}

# Prepare SSH runtime directory
mkdir -p /run/sshd

# Generate SSH host keys
ssh-keygen -A

# Start SSH server
exec /usr/sbin/sshd -D -e -p "$SSH_PORT" \
    -o PasswordAuthentication=no \
    -o PermitRootLogin=prohibit-password
