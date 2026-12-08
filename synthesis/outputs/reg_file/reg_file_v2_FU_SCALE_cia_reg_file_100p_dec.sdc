# ####################################################################

#  Created by Genus(TM) Synthesis Solution 21.19-s055_1 on Mon Dec 07 17:21:28 PST 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design reg_file

create_clock -name "clk" -period 0.6 -waveform {0.0 0.3} [get_ports clk]
set_load -pin_load 0.002 [get_ports done]
set_load -pin_load 0.002 [get_ports {rdata[15]}]
set_load -pin_load 0.002 [get_ports {rdata[14]}]
set_load -pin_load 0.002 [get_ports {rdata[13]}]
set_load -pin_load 0.002 [get_ports {rdata[12]}]
set_load -pin_load 0.002 [get_ports {rdata[11]}]
set_load -pin_load 0.002 [get_ports {rdata[10]}]
set_load -pin_load 0.002 [get_ports {rdata[9]}]
set_load -pin_load 0.002 [get_ports {rdata[8]}]
set_load -pin_load 0.002 [get_ports {rdata[7]}]
set_load -pin_load 0.002 [get_ports {rdata[6]}]
set_load -pin_load 0.002 [get_ports {rdata[5]}]
set_load -pin_load 0.002 [get_ports {rdata[4]}]
set_load -pin_load 0.002 [get_ports {rdata[3]}]
set_load -pin_load 0.002 [get_ports {rdata[2]}]
set_load -pin_load 0.002 [get_ports {rdata[1]}]
set_load -pin_load 0.002 [get_ports {rdata[0]}]
group_path -weight 1.000000 -name cg_enable_group_clk -through [list \
  [get_pins RC_CG_HIER_INST0/enable]  \
  [get_pins RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST1/enable]  \
  [get_pins RC_CG_HIER_INST1/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST2/enable]  \
  [get_pins RC_CG_HIER_INST2/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST3/enable]  \
  [get_pins RC_CG_HIER_INST3/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST4/enable]  \
  [get_pins RC_CG_HIER_INST4/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST5/enable]  \
  [get_pins RC_CG_HIER_INST5/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST6/enable]  \
  [get_pins RC_CG_HIER_INST6/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST7/enable]  \
  [get_pins RC_CG_HIER_INST7/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST8/enable]  \
  [get_pins RC_CG_HIER_INST8/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST9/enable]  \
  [get_pins RC_CG_HIER_INST9/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST10/enable]  \
  [get_pins RC_CG_HIER_INST10/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST11/enable]  \
  [get_pins RC_CG_HIER_INST11/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST12/enable]  \
  [get_pins RC_CG_HIER_INST12/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST13/enable]  \
  [get_pins RC_CG_HIER_INST13/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST14/enable]  \
  [get_pins RC_CG_HIER_INST14/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST15/enable]  \
  [get_pins RC_CG_HIER_INST15/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST16/enable]  \
  [get_pins RC_CG_HIER_INST16/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST0/enable]  \
  [get_pins RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST1/enable]  \
  [get_pins RC_CG_HIER_INST1/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST2/enable]  \
  [get_pins RC_CG_HIER_INST2/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST3/enable]  \
  [get_pins RC_CG_HIER_INST3/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST4/enable]  \
  [get_pins RC_CG_HIER_INST4/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST5/enable]  \
  [get_pins RC_CG_HIER_INST5/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST6/enable]  \
  [get_pins RC_CG_HIER_INST6/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST7/enable]  \
  [get_pins RC_CG_HIER_INST7/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST8/enable]  \
  [get_pins RC_CG_HIER_INST8/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST9/enable]  \
  [get_pins RC_CG_HIER_INST9/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST10/enable]  \
  [get_pins RC_CG_HIER_INST10/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST11/enable]  \
  [get_pins RC_CG_HIER_INST11/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST12/enable]  \
  [get_pins RC_CG_HIER_INST12/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST13/enable]  \
  [get_pins RC_CG_HIER_INST13/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST14/enable]  \
  [get_pins RC_CG_HIER_INST14/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST15/enable]  \
  [get_pins RC_CG_HIER_INST15/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST16/enable]  \
  [get_pins RC_CG_HIER_INST16/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST0/enable]  \
  [get_pins RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST1/enable]  \
  [get_pins RC_CG_HIER_INST1/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST2/enable]  \
  [get_pins RC_CG_HIER_INST2/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST3/enable]  \
  [get_pins RC_CG_HIER_INST3/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST4/enable]  \
  [get_pins RC_CG_HIER_INST4/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST5/enable]  \
  [get_pins RC_CG_HIER_INST5/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST6/enable]  \
  [get_pins RC_CG_HIER_INST6/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST7/enable]  \
  [get_pins RC_CG_HIER_INST7/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST8/enable]  \
  [get_pins RC_CG_HIER_INST8/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST9/enable]  \
  [get_pins RC_CG_HIER_INST9/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST10/enable]  \
  [get_pins RC_CG_HIER_INST10/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST11/enable]  \
  [get_pins RC_CG_HIER_INST11/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST12/enable]  \
  [get_pins RC_CG_HIER_INST12/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST13/enable]  \
  [get_pins RC_CG_HIER_INST13/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST14/enable]  \
  [get_pins RC_CG_HIER_INST14/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST15/enable]  \
  [get_pins RC_CG_HIER_INST15/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST16/enable]  \
  [get_pins RC_CG_HIER_INST16/RC_CGIC_INST/E] ]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports reset_n]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports start]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {addr[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {addr[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {addr[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {addr[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports write]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[15]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[14]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[13]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[12]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[11]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[10]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[9]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[8]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[7]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[6]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[5]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[4]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {wdata[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports reset_n]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports start]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {addr[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {addr[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {addr[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {addr[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports write]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[15]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[14]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[13]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[12]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[11]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[10]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[9]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[8]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[7]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[6]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[5]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[4]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.06 [get_ports {wdata[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports done]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[15]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[14]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[13]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[12]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[11]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[10]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[9]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[8]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.18 [get_ports {rdata[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports done]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[15]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[14]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[13]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[12]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[11]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[10]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[9]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[8]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -min -0.06 [get_ports {rdata[0]}]
set_max_fanout 16.000 [current_design]
set_wire_load_mode "segmented"
set_clock_uncertainty -setup 0.02 [get_clocks clk]
set_clock_uncertainty -hold 0.02 [get_clocks clk]
