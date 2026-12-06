
#!/bin/bash

set -e
set -o pipefail

cd "$(dirname "$0")"

DESIGN="${1:-baseline}"

case "$DESIGN" in
    baseline)
        ADDER=adder64.v
        ;;
    optimized)
        ADDER=adder64_cia.v
        ;;
    *)
        echo "Usage: ./run_sim.sh baseline|optimized"
        exit 1
        ;;
esac

mkdir -p results

echo "Compiling $DESIGN design..."

verilator --binary --timing --trace \
    --top-module top_tb \
    --Mdir "obj_dir_$DESIGN" \
    -Wno-fatal \
    -j 4 \
    tests/top_tb.v \
    Project_Top.v \
    dispatcher.v \
    fifo.v \
    power_controller.v \
    ALU.v \
    reg_file.v \
    "$ADDER" \
    2>&1 | tee "results/${DESIGN}_compile.log"

echo "Running functional verification..."

"./obj_dir_$DESIGN/Vtop_tb" \
    | tee "results/${DESIGN}_functional.log"

grep -q "All tests passed" \
    "results/${DESIGN}_functional.log"

echo "Running power workload..."

"./obj_dir_$DESIGN/Vtop_tb" +POWER \
    | tee "results/${DESIGN}_power.log"

grep -q "Power evaluation complete" \
    "results/${DESIGN}_power.log"

mv power.vcd "results/${DESIGN}_power.vcd"
