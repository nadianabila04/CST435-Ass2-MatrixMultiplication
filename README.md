# Distributed Matrix Multiplication Using MPI and Docker

CST435 - Parallel and Cloud Computing | Assignment 2 | Universiti Sains Malaysia | 2026/2027

## 1. Project Overview

This project implements distributed matrix multiplication using Python, Message Passing Interface (MPI), and Docker containers.

The primary deployment uses four Microsoft Azure virtual machines (VMs), each hosting one Docker container. The project applies data parallelism through row-wise matrix decomposition, where different portions of a matrix are assigned to multiple MPI processes.

The main purpose is to evaluate the performance of one, two, and four participating containers in terms of execution time, speedup, and parallel efficiency.

A local Docker deployment is also provided for development and testing.

## 2. Project Objectives

- Implement matrix multiplication using MPI-based data parallelism.
- Deploy Docker containers across multiple Microsoft Azure virtual machines.
- Establish private network communication between distributed containers.
- Verify the correctness of parallel computation against serial computation.
- Compare the performance of one, two, and four containers using different matrix sizes.

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| Python 3.12 | Main programming language |
| NumPy 2.2.6 | Matrix generation and multiplication |
| mpi4py 4.1.2 | MPI communication in Python |
| Open MPI | MPI runtime environment |
| Docker | Containerized execution environment |
| Docker Compose | Container deployment |
| Microsoft Azure | Cloud infrastructure |
| Azure VNet Peering | Cross-subscription private network connectivity |
| SSH | Remote MPI process execution |
| Bash | Automated setup, execution, and benchmarking |
| Microsoft Excel | Performance calculation and visualization |

## 4. System Architecture

### 4.1 Azure Cloud Deployment

The primary deployment consists of four Docker containers distributed across four Microsoft Azure virtual machines.

Due to the regional vCPU quota limitation, three virtual machines were deployed under Subscription A, while the fourth virtual machine was deployed under Subscription B.

All virtual machines use identical specifications.

| Specification | Configuration |
|---|---|
| Cloud Provider | Microsoft Azure |
| Region | East Asia |
| Operating System | Ubuntu Server 24.04 LTS |
| VM Size | Standard_B2als_v2 |
| Virtual CPUs | 2 vCPUs per VM |
| Memory | 4 GiB RAM per VM |
| Number of VMs | 4 |
| Containers per VM | 1 |

### Virtual Machine Configuration

| VM / Container | Subscription | Private IP Address | MPI Rank in Four-Container Execution |
|---|---|---|---|
| mpi-master | A | 10.1.0.4 | Rank 0 |
| mpi-worker1 | A | 10.1.0.5 | Rank 1 |
| mpi-worker2 | A | 10.1.0.6 | Rank 2 |
| mpi-worker3 | B | 10.2.0.4 | Rank 3 |

### Virtual Network Configuration

| Configuration | Subscription A | Subscription B |
|---|---|---|
| Virtual Network | cst435-mpi-vnet-a | cst435-mpi-vnet-b |
| Address Space | 10.1.0.0/16 | 10.2.0.0/16 |
| Subnet | mpi-subnet-a | mpi-subnet-b |
| Subnet Address Range | 10.1.0.0/24 | 10.2.0.0/24 |

Both virtual networks are connected through bidirectional Azure VNet peering.

Each virtual machine hosts one Docker container using Linux host networking. Container SSH communication uses TCP port 2222, while virtual machine administration uses TCP port 22.

MPI communication takes place through the private Azure network.

### 4.2 Local Docker Deployment

The alternative local deployment consists of four Docker containers connected through a Docker bridge network on a single physical machine.

- mpi-master: Coordinates the computation and participates as Rank 0.
- mpi-worker1: Executes Rank 1.
- mpi-worker2: Executes Rank 2.
- mpi-worker3: Executes Rank 3.

Each participating container runs one MPI process.

The local deployment is intended for development, correctness testing, and preliminary experiments. All local containers share the hardware resources of the same physical machine.

The local deployment should not be interpreted as a multi-machine cloud deployment.

## 5. Algorithm Implementation

The program uses row-wise matrix decomposition.

1. Rank 0 generates input matrices A and B.
2. MPI Scatter distributes equal row blocks of Matrix A among the participating processes.
3. MPI Broadcast distributes the complete Matrix B to all processes.
4. Each process performs local matrix multiplication using NumPy.
5. MPI Gather collects the partial results into the final Matrix C.
6. The parallel result is compared with the serial result using NumPy allclose().
7. Execution time, process distribution, speedup, efficiency, and validation results are displayed.

The total matrix size remains unchanged when the number of participating containers increases.

This experimental approach is known as strong scaling.

## 6. Project Structure

| File | Description |
|---|---|
| 08-matrix-matrix-product.py | Original MPI reference implementation |
| matrix_multiplication.py | Main MPI matrix multiplication implementation |
| Dockerfile | Shared Docker image configuration |
| requirements.txt | Python dependencies |
| entrypoint.sh | Initializes SSH server and generates SSH host keys |
| compose-cloud.yaml | Cloud container configuration |
| setup-cloud.sh | Automates per-VM container setup and SSH configuration |
| run-cloud.sh | Executes cloud-based MPI experiments |
| benchmark-cloud.sh | Automates cloud benchmarking and CSV generation |
| compose.yaml | Local master and worker container configuration |
| setup.sh | Automates local Docker setup and SSH configuration |
| run.sh | Executes individual local experiments |
| benchmark.sh | Automates local benchmarking and CSV generation |
| .dockerignore | Excludes unnecessary files from Docker builds |
| .gitignore | Excludes local and generated files from Git |
| .gitattributes | Preserves Linux-compatible line endings |
| LICENSE | Original reference source license |
| README.md | Project documentation |

## 7. Azure Cloud Deployment

### 7.1 Infrastructure Prerequisites

The cloud deployment requires:

- Microsoft Azure subscription access.
- Four Linux virtual machines.
- Docker Engine installed on each virtual machine.
- Docker Compose plugin.
- Git.
- SSH authentication.
- Private network connectivity between all participating virtual machines.

The Azure infrastructure must be provisioned manually before executing the deployment scripts.

The deployment scripts do not automatically create Azure virtual machines or virtual networks.

When using separate virtual networks, configure non-overlapping address spaces and bidirectional VNet peering.

Ensure that the peering state is Connected and the synchronization status is Fully Synchronized.

Configure the network security groups to allow the required private SSH and MPI communication between participating virtual machines, including TCP port 2222 and dynamically selected MPI TCP ports.

Restrict public SSH access on port 22 to authorized sources. Container SSH and MPI communication ports should not be exposed publicly.

### 7.2 Install Docker Engine

Install Docker Engine and the Docker Compose plugin on each Ubuntu virtual machine.

Official installation instructions:

https://docs.docker.com/engine/install/ubuntu/

Configure Docker access for authorized users. Membership in the Docker group grants root-equivalent privileges.

Verify the installation:

```bash
docker --version
docker compose version
docker run --rm hello-world
```

If these commands execute successfully, the Docker environment is ready.

Python, NumPy, mpi4py, Open MPI, and SSH are installed automatically inside the Docker image.

### 7.3 Clone the Repository

Clone the same repository revision on all four virtual machines.

```bash
git clone https://github.com/nadianabila04/CST435-Ass2-MatrixMultiplication.git
```

Navigate into the project directory:

```bash
cd CST435-Ass2-MatrixMultiplication
```

If the repository is private, authenticate with GitHub using an authorized account.

If the cloud deployment files have not yet been merged into the main branch, switch to the cloud-deployment branch:

```bash
git switch cloud-deployment
```

### 7.4 Configure the Master Container

On the mpi-master virtual machine, execute:

```bash
bash setup-cloud.sh mpi-master
```

The script performs the following tasks:

1. Builds the Docker image if it does not already exist.
2. Starts the master container.
3. Initializes the SSH server.
4. Generates SSH authentication keys if required.
5. Displays the master public SSH key.
6. Verifies the container environment.

Copy the complete master public SSH key displayed by the script.

The public key will be used to configure passwordless SSH authentication on the worker containers.

### 7.5 Configure the Worker Containers

On the mpi-worker1 virtual machine:

```bash
bash setup-cloud.sh mpi-worker1
```

On the mpi-worker2 virtual machine:

```bash
bash setup-cloud.sh mpi-worker2
```

On the mpi-worker3 virtual machine:

```bash
bash setup-cloud.sh mpi-worker3
```

Paste the complete master public SSH key when prompted.

The setup script configures the worker container and adds the master public key to its authorized SSH keys.

Private SSH keys and authentication credentials must not be committed to GitHub.

Existing Docker images are reused by the setup script. If the source code or Dockerfile is modified, rebuild the image and recreate the affected containers before configuring SSH again.

### 7.6 Verify Private Network Connectivity

From the mpi-master virtual machine, execute:

```bash
ping -c 4 10.1.0.5
ping -c 4 10.1.0.6
ping -c 4 10.2.0.4
```

Successful ping tests should show 0% packet loss.

This verifies private network connectivity between the master and worker virtual machines.

### 7.7 Verify Container SSH Connectivity

Check the running master container:

```bash
docker ps
```

Verify SSH connectivity from the master container to the worker containers:

```bash
docker exec mpi-master ssh -p 2222 -o StrictHostKeyChecking=accept-new root@10.1.0.5 hostname
```

```bash
docker exec mpi-master ssh -p 2222 -o StrictHostKeyChecking=accept-new root@10.1.0.6 hostname
```

```bash
docker exec mpi-master ssh -p 2222 -o StrictHostKeyChecking=accept-new root@10.2.0.4 hostname
```

Verify SSH host fingerprints through a trusted channel before accepting new host keys.

The expected hostnames are:

```text
mpi-worker1
mpi-worker2
mpi-worker3
```

Successful host-level ping tests alone do not verify container SSH or MPI connectivity. Both network and container connectivity should be verified before running the program.

## 8. Local Docker Deployment

### 8.1 Installation and Prerequisites

The following instructions are intended for Windows users.

Required software:

- Git
- WSL 2 with Ubuntu
- Docker Desktop
- Visual Studio Code (optional)
- Microsoft Excel or another spreadsheet application

### 8.2 Install WSL and Ubuntu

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

### 8.3 Install Docker Desktop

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

### 8.4 Clone the Repository

```bash
git clone https://github.com/nadianabila04/CST435-Ass2-MatrixMultiplication.git
```

Navigate into the project directory:

```bash
cd CST435-Ass2-MatrixMultiplication
```

Windows users may also clone the repository using Windows PowerShell or GitHub Desktop and access the project directory through WSL.

### 8.5 Set Up the Local Environment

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

Check the running containers:

```bash
docker compose ps
```

All four containers should be running after setup.

Python and MPI dependencies are installed inside the Docker image. Separate installation of these dependencies on the local computer is not required.

Ensure that all shell scripts use LF line endings.

## 9. Running the Program

### 9.1 Cloud-Based Execution

Execute the following commands from the project directory on the mpi-master virtual machine.

The cloud execution script accepts two arguments:

```bash
bash run-cloud.sh <number_of_containers> <matrix_size>
```

The cloud script supports one, two, three, and four MPI processes. However, the main benchmark experiment uses only one, two, and four containers.

#### Single-Container Execution

```bash
bash run-cloud.sh 1 4000
```

#### Two-Container Execution

```bash
bash run-cloud.sh 2 4000
```

#### Four-Container Execution

Configure the private IP address of mpi-worker3:

```bash
export WORKER3_IP=10.2.0.4
```

Execute the program:

```bash
bash run-cloud.sh 4 4000
```

The default private IP addresses for the master, worker1, and worker2 are configured in run-cloud.sh.

If the IP addresses change, they can be configured using environment variables:

```bash
export MASTER_IP=10.1.0.4
export WORKER1_IP=10.1.0.5
export WORKER2_IP=10.1.0.6
export WORKER3_IP=10.2.0.4
```

The cloud execution script uses the eth0 network interface for MPI TCP communication.

Verify the network interface name if deploying the program in a different cloud environment.

### 9.2 Local Execution

The local execution script accepts two arguments:

```bash
bash run.sh <number_of_containers> <matrix_size>
```

Supported local container counts are one, two, and four.

#### Small Matrix Correctness Testing

```bash
bash run.sh 4 4
```

#### Single-Container Execution

```bash
bash run.sh 1 1000
```

#### Two-Container Execution

```bash
bash run.sh 2 1000
```

#### Four-Container Execution

```bash
bash run.sh 4 1000
```

#### Larger Matrix Testing

```bash
bash run.sh 4 2000
bash run.sh 4 4000
```

### 9.3 Program Output

The matrix size must be a positive integer divisible by the number of MPI processes.

The program displays:

- Matrix size.
- Number of MPI processes.
- Rows per process.
- Number of unique hostnames.
- Process distribution.
- Serial execution time.
- Parallel execution time.
- Serial-based speedup.
- Serial-based efficiency.
- Correctness validation.

For four-container execution, the expected output includes:

```text
Unique hostnames  : 4
Validation        : PASSED
```

The number of unique hostnames should match the number of participating containers.

## 10. Experimental Methodology

### 10.1 Input Data

The input matrices are generated synthetically using NumPy.

- Matrix values: Integers from 1 to 9.
- Data type: Float64.
- Random seed: 42.

A fixed random seed ensures reproducible input matrices for each matrix size.

### 10.2 Experimental Configuration

| Parameter | Configuration |
|---|---|
| Matrix Sizes | 500, 1000, 2000, 4000 |
| Container Counts | 1, 2, 4 |
| MPI Processes per Container | 1 |
| Repetitions per Configuration | 5 |
| Computational Threads per Process | 1 |
| Runtime Measurement | MPI.Wtime() |
| Statistical Method | Average execution time |
| Correctness Verification | NumPy allclose() |

Total experiments:

```text
4 matrix sizes x 3 container configurations x 5 repetitions = 60 experiments
```

Warm-up computations are performed before timing to reduce first-call initialization effects.

The measured MPI execution time includes data distribution, local computation, result gathering, and synchronization.

Container startup, input generation, warm-up, and correctness verification are excluded from the measured parallel execution time.

## 11. Automated Benchmarking

### 11.1 Cloud Benchmarking

Ensure that all four virtual machines and their respective containers are running.

Verify private network connectivity and container SSH connectivity before starting the benchmark.

From the master virtual machine:

```bash
export WORKER3_IP=10.2.0.4
```

#### Pilot Benchmark

```bash
bash benchmark-cloud.sh pilot
```

The pilot benchmark performs eight experiments for preliminary verification.

#### Full Benchmark

```bash
bash benchmark-cloud.sh full
```

The full benchmark script automatically:

- Tests all four selected matrix sizes.
- Tests one, two, and four participating containers.
- Repeats each configuration five times.
- Verifies correctness and participating hostname count.
- Records the experimental results into a CSV file.

Unused cloud containers may remain running but do not participate in the computation.

The generated CSV file is stored in:

```text
results/
```

Example filename:

```text
cloud_full_YYYYMMDD_HHMMSS.csv
```

### 11.2 Local Benchmarking

Ensure that the local environment has been configured using setup.sh.

Run:

```bash
bash benchmark.sh
```

The local benchmark script automatically:

- Tests all selected matrix sizes.
- Tests one, two, and four containers.
- Starts and stops workers according to the configuration.
- Repeats each configuration five times.
- Verifies correctness and container count.
- Saves the experimental results into a CSV file.

Example filename:

```text
benchmark_YYYYMMDD_HHMMSS.csv
```

Windows users can open the results folder using:

```bash
explorer.exe results
```

Avoid running heavy applications or other benchmarks simultaneously.

Generated benchmark results are excluded from Git by default and should be backed up separately.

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

For the main assignment comparison, container-based speedup and efficiency are calculated separately using the average single-container MPI execution time as the baseline.

## 13. Performance Analysis and Results

Performance analysis is conducted using Microsoft Excel.

### 13.1 Average Execution Time

For each matrix size and container configuration, calculate the average of the five parallel execution times.

```text
Average Execution Time = Sum of Execution Times / Number of Runs
```

All five valid repetitions should be included in the average calculation.

### 13.2 Container-Based Speedup

```text
Speedup = T1 / Tp
```

Where:

- T1 is the average MPI execution time using one container.
- Tp is the average MPI execution time using p containers.
- p is the number of participating containers.

### 13.3 Container-Based Parallel Efficiency

```text
Efficiency (%) = (Speedup / p) x 100
```

The single-container configuration has a baseline speedup of 1 and efficiency of 100%.

This baseline efficiency does not represent CPU utilization.

### 13.4 Cloud Benchmark Results

The full cloud benchmark was conducted on 22 December 2026.

All 60 benchmark experiments completed successfully and passed correctness validation.

The results were recorded in:

```text
cloud_full_20261222_103900.csv
```

#### Average Execution Time

| Matrix Size | 1 Container (s) | 2 Containers (s) | 4 Containers (s) |
|---|---:|---:|---:|
| 500 | 0.006521 | 0.012348 | 0.018203 |
| 1000 | 0.045206 | 0.049552 | 0.059224 |
| 2000 | 0.345497 | 0.263469 | 0.265450 |
| 4000 | 2.729696 | 1.716124 | 1.440415 |

#### Container-Based Speedup

| Matrix Size | 1 Container | 2 Containers | 4 Containers |
|---|---:|---:|---:|
| 500 | 1.0000 | 0.5281 | 0.3582 |
| 1000 | 1.0000 | 0.9123 | 0.7633 |
| 2000 | 1.0000 | 1.3113 | 1.3016 |
| 4000 | 1.0000 | 1.5906 | 1.8951 |

#### Container-Based Parallel Efficiency

| Matrix Size | 1 Container | 2 Containers | 4 Containers |
|---|---:|---:|---:|
| 500 | 100.00% | 26.41% | 8.96% |
| 1000 | 100.00% | 45.61% | 19.08% |
| 2000 | 100.00% | 65.57% | 32.54% |
| 4000 | 100.00% | 79.53% | 47.38% |

### 13.5 Summary of Findings

- Single-container execution achieved the lowest average execution time for smaller matrix sizes of 500 and 1000.
- Two-container execution achieved the lowest average execution time for matrix size 2000.
- Four-container execution achieved the lowest average execution time for matrix size 4000.
- The highest speedup achieved was 1.8951 using four containers for matrix size 4000.
- The highest multi-container parallel efficiency achieved was 79.53% using two containers for matrix size 4000.
- Increasing the number of containers does not always improve performance.
- Larger computational workloads benefit more from distributed parallel execution.

Communication overhead and synchronization may reduce the performance benefits of parallel execution for smaller matrices. However, these overheads were not measured separately.

The reported performance results are obtained from the Azure cloud deployment, not the local Docker deployment.

## 14. Stopping and Restarting the Environment

### 14.1 Local Deployment

To stop all local containers:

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

Removing containers also removes their existing SSH configuration.

Run the setup script again after removing containers:

```bash
bash setup.sh
```

### 14.2 Cloud Deployment

On each respective virtual machine, stop the existing container using:

```bash
docker stop <node-name>
```

Restart the existing container using:

```bash
docker start <node-name>
```

Replace `<node-name>` with the corresponding container name.

For example, on the master virtual machine:

```bash
docker stop mpi-master
docker start mpi-master
```

If the cloud containers are removed, execute the appropriate setup-cloud.sh command again and reconfigure SSH authentication.

After completing the experiments and backing up the benchmark results, stop and deallocate the Azure virtual machines through the Azure Portal when they are no longer required.

Verify that the virtual machine status is Stopped (deallocated).

Other Azure resources, such as managed disks and public IP addresses, may continue to incur charges.

After restarting the virtual machines, verify their IP addresses, container status, and network connectivity before running further experiments.

## 15. Troubleshooting

### Docker Daemon Is Not Running

For local deployment, ensure Docker Desktop is running and Ubuntu can access Docker.

For cloud deployment, verify the Docker Engine service:

```bash
sudo systemctl status docker
```

### Virtual Machine SSH Connection Timeout

Check:

- Virtual machine status.
- Current public IP address.
- SSH inbound security rule.
- Authorized source IP address.
- SSH authentication key.

### Private Network Connectivity Failure

Check:

- All participating virtual machines are running.
- Private IP addresses are correct.
- VNet peering is Connected and Fully Synchronized.
- Network security rules allow the required private traffic.

### Container SSH Connection Failure

Check:

- The container is running.
- The SSH server is running.
- The master public key is configured on the worker.
- SSH host fingerprints are correct.
- TCP port 2222 is accessible through the private network for cloud deployment.

For local deployment, the setup script can be executed again:

```bash
bash setup.sh
```

### MPI Communication Failure

Verify:

- All participating containers are running.
- Container SSH connectivity is working.
- Private IP addresses are correct.
- The configured MPI network interface is correct.

The cloud execution script uses eth0 for MPI TCP communication.

### Container Is Not Running

For local deployment:

```bash
docker compose ps -a
docker compose logs
```

For cloud deployment:

```bash
docker ps -a
docker compose -f compose-cloud.yaml logs
```

### Shell Script Line-Ending Errors

Ensure all .sh files use LF instead of CRLF.

### Matrix Size Is Not Divisible by Process Count

Choose a positive matrix size divisible by the selected number of MPI processes.

### Insufficient Memory

Check the available virtual machine memory or local Docker memory allocation.

Avoid running unnecessary applications during experiments.

### Low Speedup or Efficiency

Low performance does not necessarily indicate an incorrect implementation.

Communication overhead, synchronization, matrix size, network conditions, and shared hardware resources may affect performance.

### Useful Environment Verification Commands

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

## 16. Deployment Limitations

- Azure burstable virtual machine performance may vary depending on available CPU credits and resource utilization.
- Network conditions may affect communication between distributed containers.
- Every MPI process stores a complete copy of Matrix B.
- Matrix size must be divisible by the number of participating MPI processes.
- Communication and computation overheads are not measured separately.
- Azure infrastructure provisioning and cross-subscription VNet peering require manual configuration.
- Local Docker containers share the hardware resources of a single physical machine.
- Local and cloud execution times should not be combined into the same performance baseline.

## 17. Source Attribution

The original reference implementation is obtained from:

Repository: jbornschein/mpi4py-examples

https://github.com/jbornschein/mpi4py-examples

Original file: 08-matrix-matrix-product.py

The original reference code and its MIT license are retained in this repository.

The project implementation uses a different row-wise decomposition approach with collective MPI communication operations.

Project additions include:

- Row-wise matrix decomposition.
- Configurable matrix sizes.
- Reproducible input generation.
- Serial and parallel execution comparison.
- Correctness verification.
- Performance measurement.
- Local Docker and Docker Compose deployment.
- Microsoft Azure multi-VM deployment.
- Cross-subscription private network communication.
- Automated SSH configuration.
- Automated MPI execution.
- Automated benchmarking and CSV generation.

## 18. References

- MPI for Python: https://mpi4py.readthedocs.io/
- Open MPI: https://docs.open-mpi.org/
- NumPy: https://numpy.org/doc/
- Docker: https://docs.docker.com/
- Docker Engine Installation: https://docs.docker.com/engine/install/ubuntu/
- Microsoft Azure Virtual Machines: https://learn.microsoft.com/en-us/azure/virtual-machines/
- Azure Cross-Subscription VNet Peering: https://learn.microsoft.com/en-us/azure/virtual-network/create-peering-different-subscriptions
- Original MPI Examples: https://github.com/jbornschein/mpi4py-examples

---

## Course Information

Course: CST435 - Parallel and Cloud Computing

Assignment: Assignment 2

Academic Session: 2026/2027

Institution: Universiti Sains Malaysia

Developed for academic and educational purposes.