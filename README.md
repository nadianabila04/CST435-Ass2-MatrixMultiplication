
# Distributed Matrix Multiplication Using MPI and Docker

## 1. Project Overview

This project is developed for CST435 - Parallel and Cloud Computing Assignment 2.

The project implements distributed matrix multiplication using Python, Message Passing Interface (MPI), and Docker containers. It applies data parallelism through row-wise matrix decomposition, where different portions of a matrix are assigned to multiple MPI processes.

The main purpose is to investigate the performance of matrix multiplication using single-container and multi-container configurations in terms of execution time, speedup, and efficiency.

## 2. Project Objectives

- Implement matrix multiplication using MPI-based data parallelism.
- Deploy the program using Docker and Docker Compose.
- Execute distributed computation across multiple containers.
- Verify the correctness of parallel computation against serial computation.
- Compare the performance of one, two, and four containers using different matrix sizes.

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| Python | Main programming language |
| NumPy | Matrix generation and multiplication |
| mpi4py | MPI communication in Python |
| Open MPI | MPI runtime environment |
| Docker | Containerized execution environment |
| Docker Compose | Multi-container deployment |
| SSH | Remote MPI process execution |
| Bash | Automated setup and benchmarking |
| Microsoft Excel | Performance calculation and visualization |

## 4. System Architecture

The system consists of four Docker containers connected through a Docker bridge network.

- mpi-master: Coordinates the computation and participates as Rank 0.
- mpi-worker1: Executes Rank 1.
- mpi-worker2: Executes Rank 2.
- mpi-worker3: Executes Rank 3.

Each participating container runs one MPI process.

The current deployment runs on a single physical machine using multiple isolated Docker containers.

## 5. Algorithm Implementation

The program uses row-wise matrix decomposition.

1. Rank 0 generates input matrices A and B.
2. MPI Scatter distributes rows of Matrix A among the participating processes.
3. MPI Broadcast distributes the complete Matrix B to all processes.
4. Each process performs local matrix multiplication using NumPy.
5. MPI Gather collects the partial results into the final Matrix C.
6. The parallel result is compared with the serial result using NumPy allclose().
7. Execution time, speedup, efficiency, and validation results are displayed.

The total matrix size remains unchanged when the number of containers increases. This experimental approach is known as strong scaling.

## 6. Project Structure

| File | Description |
|---|---|
| 08-matrix-matrix-product.py | Original MPI reference implementation |
| matrix_multiplication.py | Main matrix multiplication implementation |
| Dockerfile | Docker image configuration |
| compose.yaml | Master and worker container configuration |
| requirements.txt | Python dependencies |
| entrypoint.sh | Initializes the SSH server |
| setup.sh | Automates Docker setup and SSH configuration |
| run.sh | Executes individual experiments |
| benchmark.sh | Automates repeated experiments and CSV generation |
| .dockerignore | Excludes unnecessary files from Docker builds |
| .gitignore | Excludes local and generated files from Git |
| .gitattributes | Preserves Linux-compatible line endings |
| LICENSE | Original reference source license |
| README.md | Project documentation |

## 7. Installation and Prerequisites

The following instructions are intended for Windows users.

Required software:

- Git
- WSL 2 with Ubuntu
- Docker Desktop
- Visual Studio Code (optional)
- Microsoft Excel or another spreadsheet application

Python, NumPy, mpi4py, Open MPI, and SSH are installed automatically inside the Docker image. Separate local installation of these dependencies is not required for Docker-based execution.

### 7.1 Install WSL and Ubuntu

Open Windows PowerShell as Administrator:

```powershell
wsl --install -d Ubuntu
```

Restart the computer if required.

Open Ubuntu and complete the initial username and password configuration.

Verify the WSL version:

```powershell
wsl -l -v
```

Ensure Ubuntu is using WSL version 2.

### 7.2 Install Docker Desktop

Download Docker Desktop from:

https://www.docker.com/products/docker-desktop/

Install Docker Desktop and configure it to use the WSL 2 backend with Ubuntu integration.

Start Docker Desktop before running the project.

Open the Ubuntu terminal and verify Docker:

```bash
docker --version
docker compose version
docker run --rm hello-world
```

If these commands execute successfully, the Docker environment is ready.

### 7.3 Clone the Repository

Clone the repository using Git:

```bash
git clone https://github.com/nadianabila04/CST435-Ass2-MatrixMultiplication.git
```

Navigate into the project directory:

```bash
cd CST435-Ass2-MatrixMultiplication
```

If the repository is private, ensure that you have accepted the collaborator invitation and authenticated with GitHub.

Windows users may also clone the repository using GitHub Desktop or Windows Command Prompt, then access the project directory through WSL.

## 8. Setting Up the Environment

Make sure Docker Desktop is running.

From the project directory in the Ubuntu terminal, execute:

```bash
bash setup.sh
```

This script automatically:

1. Builds the Docker image.
2. Starts the master and worker containers.
3. Generates SSH authentication keys.
4. Distributes the public key to the worker containers.
5. Verifies passwordless SSH connectivity.

The expected final message is:

```text
MPI environment setup completed!
```

Check the running containers:

```bash
docker compose ps
```

All four containers should be running after setup.

SSH keys are generated inside the containers and must not be committed to GitHub.

## 9. Running the Program

The execution script accepts two arguments:

```bash
bash run.sh <number_of_containers> <matrix_size>
```

Supported container counts are 1, 2, and 4.

The matrix size must be a positive integer divisible by the number of MPI processes.

### 9.1 Correctness Testing

Run a small matrix multiplication:

```bash
bash run.sh 4 4
```

The program displays Matrix A, Matrix B, the serial result, and the parallel result.

Ensure that the output contains:

```text
Unique hostnames  : 4
Validation        : PASSED
```

### 9.2 Single-Container Execution

```bash
bash run.sh 1 1000
```

### 9.3 Two-Container Execution

```bash
bash run.sh 2 1000
```

### 9.4 Four-Container Execution

```bash
bash run.sh 4 1000
```

### 9.5 Larger Matrix Testing

```bash
bash run.sh 4 2000
bash run.sh 4 4000
```

The program displays:

- Matrix size
- Number of MPI processes
- Rows per process
- Number of unique hostnames
- Process distribution
- Serial execution time
- Parallel execution time
- Serial-based speedup
- Serial-based efficiency
- Correctness validation

## 10. Experimental Method

### 10.1 Input Data

The input matrices are generated synthetically using NumPy.

- Matrix values: Integers from 1 to 9
- Data type: Float64
- Random seed: 42

A fixed random seed ensures reproducible input matrices for each matrix size.

### 10.2 Experimental Configuration

| Parameter | Configuration |
|---|---|
| Matrix sizes | 500, 1000, 2000, 4000 |
| Container counts | 1, 2, 4 |
| MPI processes per container | 1 |
| Repetitions | 5 |
| Computational threads per process | 1 |
| Runtime measurement | MPI.Wtime() |
| Statistical method | Average execution time |
| Correctness verification | NumPy allclose() |

Total experiments:

4 matrix sizes x 3 container configurations x 5 repetitions = 60 runs per machine.

Warm-up computations are performed before timing to reduce first-call initialization effects.

The measured MPI execution time includes data distribution, local computation, result gathering, and synchronization. Container startup, input generation, warm-up, and correctness verification are excluded from the measured parallel execution time.

## 11. Running Automated Benchmarks

Ensure that the environment has been configured using setup.sh.

Run:

```bash
bash benchmark.sh
```

The benchmark script automatically:

- Tests all selected matrix sizes.
- Tests one, two, and four containers.
- Starts and stops workers according to the configuration.
- Repeats each configuration five times.
- Verifies correctness and container count.
- Saves the experimental results into a CSV file.

The generated CSV file is stored in:

```text
results/
```

Example filename:

```text
benchmark_YYYYMMDD_HHMMSS.csv
```

Windows users can open the results folder using:

```bash
explorer.exe results
```

Avoid running heavy applications or other benchmarks simultaneously.

If a large matrix causes memory-related errors, report the issue to the group before changing the experimental configuration.

## 12. Understanding the CSV Results

| Column | Description |
|---|---|
| matrix_size | Input matrix dimension |
| containers | Number of participating containers |
| processes | Number of MPI processes |
| run | Experiment repetition number |
| serial_time | Serial execution time in seconds |
| parallel_time | MPI execution time in seconds |
| serial_speedup | Serial time divided by parallel time |
| serial_efficiency | Serial-based parallel efficiency (%) |
| validation | Correctness verification result |

The CSV contains raw experimental measurements.

The speedup and efficiency recorded in the CSV use serial NumPy execution as their baseline.

For the main assignment comparison, container-based speedup and efficiency must be calculated separately using the single-container MPI execution time as the baseline.

## 13. Manual Performance Analysis

Performance analysis will be conducted manually using Microsoft Excel.

### 13.1 Average Execution Time

For each matrix size and container configuration, calculate the average of the five parallel execution times.

Average execution time = Sum of execution times / Number of runs

Excel formula example:

```excel
=AVERAGE(B2:F2)
```

### 13.2 Container-Based Speedup

Speedup = T1 / Tp

Where:

- T1 is the average MPI execution time using one container.
- Tp is the average MPI execution time using p containers.
- p is the number of participating containers.

### 13.3 Container-Based Efficiency

Efficiency (%) = (Speedup / p) x 100

The single-container configuration has a baseline speedup of 1 and efficiency of 100%.

### 13.4 Results Summary

Prepare a summary table for each matrix size.

| Containers | Average Runtime (s) | Speedup | Efficiency (%) |
|---|---|---|---|
| 1 | Measured average | 1.00 | 100 |
| 2 | Measured average | Calculated | Calculated |
| 4 | Measured average | Calculated | Calculated |

Prepare graphs for:

- Average execution time
- Container-based speedup
- Container-based efficiency

Discuss how matrix size and container count affect performance.

Multiple containers are not necessarily faster due to communication overhead, synchronization, and shared hardware resources.

All five valid repetitions should be included in the average calculation.

## 14. Recording the Experimental Environment

Each member conducting experiments should record:

- Machine identifier
- Operating system
- CPU model
- Number of physical CPU cores
- Number of logical processors
- Installed RAM
- Docker CPU and memory allocation
- Docker version
- Docker Compose version
- Python version inside the container
- Open MPI version
- NumPy and mpi4py versions

Useful commands:

```bash
lscpu
free -h
docker --version
docker compose version
docker info
docker exec mpi-master python --version
docker exec mpi-master mpirun --version
docker exec mpi-master python -m pip show numpy mpi4py
```

When comparing different physical machines, calculate speedup using the single-container baseline of each respective machine.

Do not combine execution times from different machines into the same baseline calculation.

## 15. Stopping and Restarting Containers

To stop all containers:

```bash
docker compose stop
```

To restart existing containers:

```bash
docker compose start
```

To remove the containers and Docker network:

```bash
docker compose down
```

Removing containers also removes their SSH configuration.

Run the setup script again after removing containers:

```bash
bash setup.sh
```

If the Python source code or Dockerfile is modified, run setup.sh again to rebuild and configure the environment.

## 16. Troubleshooting

### Docker daemon is not running

Ensure Docker Desktop is running and Ubuntu can access Docker.

### SSH connection fails

Run the environment setup again:

```bash
bash setup.sh
```

### Container is not running

Check the container status:

```bash
docker compose ps -a
```

Check the logs:

```bash
docker compose logs
```

### Shell script line-ending errors

Ensure all .sh files use LF instead of CRLF.

### Matrix size is not divisible by process count

Choose a matrix size divisible by the selected number of processes.

### Insufficient memory

Close unnecessary applications and check Docker memory allocation.

If necessary, discuss a smaller maximum matrix size with the group.

### Low speedup or efficiency

Low performance does not necessarily indicate an incorrect implementation. Communication overhead, synchronization, matrix size, and shared hardware resources may affect the results.

## 17. Current Deployment Limitations

- All containers currently share one physical machine.
- Increasing container count does not increase the available physical hardware.
- Every MPI process stores a complete copy of Matrix B.
- Matrix size must be divisible by the number of MPI processes.
- Performance may vary depending on hardware and background applications.
- The current local deployment should not be interpreted as a multi-machine cloud deployment.

## 18. Source Attribution

The original reference implementation is obtained from:

Repository: jbornschein/mpi4py-examples

https://github.com/jbornschein/mpi4py-examples

Original file: 08-matrix-matrix-product.py

The original reference code and its MIT license are retained in this repository.

The project implementation uses a different row-wise decomposition approach with collective MPI communication operations.

Project additions include:

- Row-wise matrix decomposition
- Configurable matrix sizes
- Reproducible input generation
- Serial and parallel execution comparison
- Correctness verification
- Performance measurement
- Docker and Docker Compose deployment
- Automated SSH configuration
- Automated benchmarking and CSV generation

## 19. References

- MPI for Python: https://mpi4py.readthedocs.io/
- Open MPI: https://docs.open-mpi.org/
- NumPy: https://numpy.org/doc/
- Docker: https://docs.docker.com/
- Original MPI examples: https://github.com/jbornschein/mpi4py-examples

## 20. Course Information

Course: CST435 - Parallel and Cloud Computing

Assignment: Assignment 2

Academic Session: 2026/2027

Institution: Universiti Sains Malaysia

Developed for academic and educational purposes.

