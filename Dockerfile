
# Base image
FROM python:3.12-slim-bookworm

# Install Open MPI and SSH
RUN apt-get update && apt-get install -y --no-install-recommends \
    openmpi-bin \
    libopenmpi-dev \
    openssh-server \
    openssh-client \
    && rm -rf /var/lib/apt/lists/* \
    && rm -f /etc/ssh/ssh_host_*

# Set working directory
WORKDIR /app

# Install Python dependencies
COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY matrix_multiplication.py .
COPY entrypoint.sh /entrypoint.sh

# Prepare entrypoint script
RUN chmod +x /entrypoint.sh

# Limit computational threads
ENV OPENBLAS_NUM_THREADS=1
ENV OMP_NUM_THREADS=1
ENV MKL_NUM_THREADS=1

# Enable Open MPI execution inside root containers
ENV OMPI_ALLOW_RUN_AS_ROOT=1
ENV OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1

# Default command
CMD ["/entrypoint.sh"]
