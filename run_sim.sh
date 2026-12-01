#!/bin/bash

set -e
set -o pipefail

cd "$(dirname "$0")"

echo "Compiling design..."

verilator --binary --timing --trace \
    --top-module top_tb \
    -Wno-fatal \
    -j 4 \
    tests/top_tb.v \
    *.v

echo "Running simulation..."

./obj_dir/Vtop_tb "$@" | tee simulation.log