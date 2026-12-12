
#!/bin/bash

set -euo pipefail

# Experiment configurations
MATRIX_SIZES=(500 1000 2000 4000)
PROCESS_COUNTS=(1 2 4)
REPEATS=5

# Create results directory
mkdir -p results

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUTPUT_FILE="results/benchmark_${TIMESTAMP}.csv"

# Create CSV header
echo "matrix_size,containers,processes,run,serial_time,parallel_time,serial_speedup,serial_efficiency,validation" > "$OUTPUT_FILE"

echo "=========================================="
echo "CST435 - MPI Performance Benchmark"
echo "=========================================="

for matrix_size in "${MATRIX_SIZES[@]}"; do

    for processes in "${PROCESS_COUNTS[@]}"; do

        # Start or stop workers based on configuration
        case "$processes" in
            1)
                docker compose stop mpi-worker1 mpi-worker2 mpi-worker3
                ;;
            2)
                docker compose start mpi-worker1
                docker compose stop mpi-worker2 mpi-worker3
                ;;
            4)
                docker compose start mpi-worker1 mpi-worker2 mpi-worker3
                ;;
        esac

        sleep 3

        for ((run=1; run<=REPEATS; run++)); do

            echo ""
            echo "Matrix: ${matrix_size}x${matrix_size}"
            echo "Containers: $processes"
            echo "Run: $run/$REPEATS"

            # Execute experiment
            output=$(bash run.sh "$processes" "$matrix_size")

            echo "$output"

            # Extract results
            serial_time=$(echo "$output" | awk '/Serial time/ {print $4}')

            parallel_time=$(echo "$output" | awk '/Parallel time/ {print $4}')

            speedup=$(echo "$output" | awk '/Speedup/ {print $3}' | tr -d 'x')

            efficiency=$(echo "$output" | awk '/Efficiency/ {print $3}' | tr -d '%')

            validation=$(echo "$output" | awk '/Validation/ {print $3}')

            host_count=$(echo "$output" | awk '/Unique hostnames/ {print $4}')

            # Verify experiment result
            if [[ "$validation" != "PASSED" ]]; then
                echo "Error: Correctness validation failed."
                exit 1
            fi

            if [[ "$host_count" != "$processes" ]]; then
                echo "Error: Unexpected container count."
                exit 1
            fi

            # Save result to CSV
            echo "$matrix_size,$host_count,$processes,$run,$serial_time,$parallel_time,$speedup,$efficiency,$validation" >> "$OUTPUT_FILE"

            sleep 2

        done

    done

done

echo ""
echo "=========================================="
echo "Benchmark completed successfully!"
echo "Results saved to: $OUTPUT_FILE"
echo "=========================================="
