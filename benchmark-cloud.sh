
#!/bin/bash

set -euo pipefail

# Move to project directory
cd "$(dirname "${BASH_SOURCE[0]}")"

# Select benchmark mode
MODE=${1:-pilot}

case "$MODE" in

    pilot)
        MATRIX_SIZES=(1000 4000)
        PROCESS_COUNTS=(1 2)
        REPEATS=2
        ;;

    full)
        MATRIX_SIZES=(500 1000 2000 4000)
        PROCESS_COUNTS=(1 2 4)
        REPEATS=5

        if [[ -z "${WORKER3_IP:-}" ]]; then
            echo "Error: Worker3 IP address is not configured."
            exit 1
        fi
        ;;

    *)
        echo "Usage: bash benchmark-cloud.sh [pilot|full]"
        exit 1
        ;;

esac

# Create results directory
mkdir -p results

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUTPUT_FILE="results/cloud_${MODE}_${TIMESTAMP}.csv"

# Calculate total experiments
TOTAL=$((${#MATRIX_SIZES[@]} * ${#PROCESS_COUNTS[@]} * REPEATS))
COMPLETED=0

# Create CSV header
echo "matrix_size,containers,processes,run,serial_time,parallel_time,serial_speedup,serial_efficiency,validation" > "$OUTPUT_FILE"

echo "=========================================="
echo "CST435 - Cloud MPI Performance Benchmark"
echo "=========================================="
echo "Mode: $MODE"
echo "Total experiments: $TOTAL"
echo "Output file: $OUTPUT_FILE"

for matrix_size in "${MATRIX_SIZES[@]}"; do

    for processes in "${PROCESS_COUNTS[@]}"; do

        for ((run=1; run<=REPEATS; run++)); do

            echo ""
            echo "Matrix: ${matrix_size}x${matrix_size}"
            echo "Containers: $processes"
            echo "Run: $run/$REPEATS"

            # Execute distributed experiment
            if ! output=$(bash run-cloud.sh "$processes" "$matrix_size"); then
                echo "$output"
                echo "Error: MPI execution failed."
                exit 1
            fi

            echo "$output"

            # Extract performance results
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

            # Verify performance metrics
            for metric in "$serial_time" "$parallel_time" "$speedup" "$efficiency"; do
                if ! [[ "$metric" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
                    echo "Error: Invalid performance metric."
                    exit 1
                fi
            done

            # Save result to CSV
            echo "$matrix_size,$host_count,$processes,$run,$serial_time,$parallel_time,$speedup,$efficiency,$validation" >> "$OUTPUT_FILE"

            COMPLETED=$((COMPLETED + 1))

            echo "Progress: $COMPLETED/$TOTAL experiments"

            sleep 2

        done

    done

done

echo ""
echo "=========================================="
echo "Benchmark completed successfully!"
echo "Completed experiments: $COMPLETED/$TOTAL"
echo "Results saved to: $OUTPUT_FILE"
echo "=========================================="
