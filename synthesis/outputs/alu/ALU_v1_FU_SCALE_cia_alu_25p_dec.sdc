# ####################################################################

#  Created by Genus(TM) Synthesis Solution 21.19-s055_1 on Mon Dec 07 17:07:41 PST 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design ALU

create_clock -name "clk" -period 0.6 -waveform {0.0 0.3} [get_ports clk]
set_load -pin_load 0.002 [get_ports done]
set_load -pin_load 0.002 [get_ports {result[15]}]
set_load -pin_load 0.002 [get_ports {result[14]}]
set_load -pin_load 0.002 [get_ports {result[13]}]
set_load -pin_load 0.002 [get_ports {result[12]}]
set_load -pin_load 0.002 [get_ports {result[11]}]
set_load -pin_load 0.002 [get_ports {result[10]}]
set_load -pin_load 0.002 [get_ports {result[9]}]
set_load -pin_load 0.002 [get_ports {result[8]}]
set_load -pin_load 0.002 [get_ports {result[7]}]
set_load -pin_load 0.002 [get_ports {result[6]}]
set_load -pin_load 0.002 [get_ports {result[5]}]
set_load -pin_load 0.002 [get_ports {result[4]}]
set_load -pin_load 0.002 [get_ports {result[3]}]
set_load -pin_load 0.002 [get_ports {result[2]}]
set_load -pin_load 0.002 [get_ports {result[1]}]
set_load -pin_load 0.002 [get_ports {result[0]}]
group_path -weight 1.000000 -name cg_enable_group_clk -through [list \
  [get_pins RC_CG_HIER_INST0/enable]  \
  [get_pins RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST1/enable]  \
  [get_pins RC_CG_HIER_INST1/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST0/enable]  \
  [get_pins RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST1/enable]  \
  [get_pins RC_CG_HIER_INST1/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST0/enable]  \
  [get_pins RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST1/enable]  \
  [get_pins RC_CG_HIER_INST1/RC_CGIC_INST/E] ]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports reset_n]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports start]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {a[7]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {a[6]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {a[5]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {a[4]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {a[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {a[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {a[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {a[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {b[7]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {b[6]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {b[5]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {b[4]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {b[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {b[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {b[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {b[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {opcode[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {opcode[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {opcode[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports reset_n]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports start]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {a[7]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {a[6]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {a[5]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {a[4]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {a[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {a[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {a[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {a[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {b[7]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {b[6]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {b[5]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {b[4]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {b[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {b[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {b[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {b[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {opcode[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {opcode[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {opcode[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports done]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[15]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[14]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[13]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[12]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[11]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[10]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[9]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[8]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {result[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports done]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[15]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[14]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[13]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[12]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[11]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[10]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[9]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[8]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {result[0]}]
set_max_fanout 16.000 [current_design]
set_wire_load_mode "segmented"
set_clock_uncertainty -setup 0.02 [get_clocks clk]
set_clock_uncertainty -hold 0.02 [get_clocks clk]
