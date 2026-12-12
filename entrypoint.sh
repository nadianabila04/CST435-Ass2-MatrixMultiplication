#!/bin/bash

set -e

# Prepare SSH runtime directory
mkdir -p /run/sshd

# Generate SSH host keys
ssh-keygen -A

# Start SSH server
exec /usr/sbin/sshd -D -e