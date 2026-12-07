# ECE M216A Final Project — Fall 2026

**Team:** Aki Subramaniam, Jerry Huang, Jessie Chan, Emma Cao

## Deliverables

| # | Deliverable | Location |
|---|---|---|
| 1 | Synthesizable Verilog RTL (baseline and optimized) | Top-level directory |
| 2a | Self-checking testbench | `tests/top_tb.v` |
| 2b | Simulation results | `results` |
| 3 | Synthesis scripts | `synthesis/scripts/` |
| 3 | Timing constraints — baseline | `synthesis/outputs/baseline/Project_Top_v1_baseline.sdc` |
| 3 | Timing constraints — optimized | `synthesis/outputs/optimized/Project_Top_v10_cia_adder_opt_high_inc_fanout16_reduced_voltage.sdc` |
| 4 | PPA reports — baseline | `synthesis/reports/baseline/` |
| 4 | PPA reports — optimized | `synthesis/reports/optimized/` |

### Baseline — `Project_Top_v1_baseline`
 
Every block is synthesized from RTL in a single Genus run: `synthesis/Genus_Synthesis_Project_Top_baseline.tcl`.
 
```
Project_Top                   Project_Top.v
├── my_fifo                   fifo.v               fifo #(FIFO_DEPTH=3, WIDTH=139)
├── my_dispatcher             dispatcher.v
├── my_power_controller       power_controller.v   power_controller #(WAKE_CYCLES=10)
├── my_ALU                    ALU.v
├── my_adder64                adder64.v            registered wrapper
│   └── my_adder              adder64.v            adder64_ling_sp4: sparse-4 Ling / Kogge-Stone carry-select
└── my_reg_file               reg_file.v
```
 
### Optimized — `Project_Top_v10_cia_adder_opt_high_inc_fanout16_reduced_voltage`
 
The ALU and register file are synthesized on their own first. Their gate-level netlists are then read into the top-level run, `synthesis/Genus_Synthesis_Project_Top_incr_extreme_cia_adder_fanout16_reduced_voltage.tcl`, together with RTL for the other blocks.
 
```
Project_Top                   Project_Top.v
├── my_fifo                   fifo.v                                          fifo #(FIFO_DEPTH=3, WIDTH=139)
├── my_dispatcher             dispatcher.v
├── my_power_controller       power_controller.v                              power_controller #(WAKE_CYCLES=10)
├── my_ALU                    ALU_v2_FU_SCALE_cia_alu_25p_dec.vg              ← block netlist
├── my_adder64                adder64_cia.v                                   registered wrapper
│   └── my_adder              adder64_cia.v                                   adder64_cia #(BLK=8): carry-increment
└── my_reg_file               reg_file_v2_FU_SCALE_cia_reg_file_100p_dec.vg   ← block netlist
```
