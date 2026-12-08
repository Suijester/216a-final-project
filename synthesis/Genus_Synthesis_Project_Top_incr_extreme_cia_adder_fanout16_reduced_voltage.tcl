
################################################################################
# CADENCE GENUS: Logic Synthesis Tool
################################################################################

#------------------------------------------------------------------------------
# 1. Technology Libraries
#------------------------------------------------------------------------------

set LIB_PATH /w/apps4/Synopsys/TSMC/CAD_TSMC-16-ADFP-FFC_Muse/Executable_Package/Collaterals/IP/stdcell/N16ADFP_StdCell/NLDM

set LIB_SLOW $LIB_PATH/N16ADFP_StdCellss0p72v125c.lib
set LIB_FAST $LIB_PATH/N16ADFP_StdCellff0p88vm40c.lib
set LIB_TYP $LIB_PATH/N16ADFP_StdCelltt0p8v25c.lib

set LIB_IO /w/apps4/Synopsys/TSMC/CAD_TSMC-16-ADFP-FFC_Muse/Executable_Package/Collaterals/IP/stdio/N16ADFP_StdIO/NLDM/N16ADFP_StdIOss0p72v1p62v125c.lib

# Genus requires Liberty (.lib) or supported compiled library formats.
# Use the Liberty files corresponding to your DC .db libraries.

set_db init_lib_search_path [list $LIB_PATH /w/apps4/Synopsys/TSMC/CAD_TSMC-16-ADFP-FFC_Muse/Executable_Package/Collaterals/IP/stdio/N16ADFP_StdIO/NLDM/]
set_db library [list $LIB_SLOW $LIB_FAST $LIB_IO]
set_db library [list $LIB_TYP $LIB_IO]

#------------------------------------------------------------------------------
# 2. Read RTL and Elaborate
#------------------------------------------------------------------------------

# TODO: Set your design name.
set DESIGN_NAME Project_Top
set ADD_ON v10_cia_adder_opt_high_inc_fanout16_reduced_voltage
# TODO: Set your verilog file.
read_hdl -language v2001 [glob -directory ./.. adder64_cia.v ALU_v1_FU_SCALE_cia_alu_25p_dec.vg dispatcher.v fifo.v power_controller.v Project_Top.v reg_file_v2_FU_SCALE_cia_reg_file_100p_dec.vg]

elaborate $DESIGN_NAME

current_design $DESIGN_NAME

check_design -unresolved

#------------------------------------------------------------------------------
# 3. Timing Constraints - Combinational Adder
#------------------------------------------------------------------------------

# Target maximum combinational delay (ns)
# set TMAX 1.0

# Constrain all input-to-output paths
# set_max_delay $TMAX -from [all_inputs] -to [all_outputs]

# create a clock with period 600 ps
create_clock -name clk -period 0.6 [get_ports clk]
# uncertainity in spec
set_clock_uncertainty 0.02 [get_clocks clk]

# input / output delay for all ports: good rule of thumb is 30% of the clock period for the input/output delay, because third of the delay will be spent inside the block and the rest outside
set ALL_IN_BUT_CLK [remove_from_collection [all_inputs] clk]
set_input_delay 0.18 -clock clk $ALL_IN_BUT_CLK
set_input_delay -min 0.06 -clock clk $ALL_IN_BUT_CLK
set_output_delay 0.18 -clock clk [all_outputs]
set_output_delay -min -0.06 -clock clk [all_outputs]

# output load according to the pin capacitance of the io cells in the n16 library
set_load 0.00195200 [all_outputs]

# set input driving cells, assuming they are all also attached to the io cells
set_driving_cell -lib_cell PDCDG_H -pin C $ALL_IN_BUT_CLK

# set max fanout to 16, a standard number, for power optimizations
set_max_fanout 16 [get_designs *]

#------------------------------------------------------------------------------
# 4. Synthesis Settings
#------------------------------------------------------------------------------

# High effort synthesis
set_db syn_generic_effort high
set_db syn_map_effort high
set_db syn_opt_effort extreme

# Don't flatten
set_db auto_ungroup none

# Area optimization
# No explicit maximum area: optimize subject to timing constraints.

# Clock gating enabled
set_db lp_insert_clock_gating true

#------------------------------------------------------------------------------
# 5. Logic Synthesis
#------------------------------------------------------------------------------

syn_generic

syn_map

syn_opt -incr

#------------------------------------------------------------------------------
# 6. Reports
#------------------------------------------------------------------------------

file mkdir reports

#report_timing -max -max_paths 10 > reports/Design.setuptiming
#report_timing -min -max_paths 10 > reports/Design.holdtiming
report_timing -max_paths 20 -nworst 2 > reports/${DESIGN_NAME}_${ADD_ON}.timing
report_timing -max_paths 20 -nworst 2 -from [get_cells my_adder64/*_r_reg*] > reports/${DESIGN_NAME}_${ADD_ON}_adder.timing
report_timing -max_paths 20 -nworst 2 -to [get_cells my_ALU/*result_reg*] > reports/${DESIGN_NAME}_${ADD_ON}_alu.timing
report_timing -max_paths 20 -nworst 2 -to [get_cells my_dispatcher/*resp_data_reg*] > reports/${DESIGN_NAME}_${ADD_ON}_dispatcher.timing
report_timing -max_paths 20 -nworst 2 -to [get_cells my_fifo/memory_reg*] > reports/${DESIGN_NAME}_${ADD_ON}_fifo.timing
report_timing -max_paths 20 -nworst 2 -to [get_cells my_power_controller/*reg*] > reports/${DESIGN_NAME}_${ADD_ON}_power_controller.timing
report_timing -max_paths 20 -nworst 2 -to [get_cells my_reg_file/*reg*] > reports/${DESIGN_NAME}_${ADD_ON}_rf.timing

report_area -depth 1 > reports/${DESIGN_NAME}_${ADD_ON}.area

# read the power.vcd generated by the simulation
read_vcd -static ../results/optimized_power.vcd

report_power -by_hierarchy > reports/${DESIGN_NAME}_${ADD_ON}.power
report_gates > reports/${DESIGN_NAME}_${ADD_ON}.resources

check_design -unresolved > reports/Design_64.check_design

#------------------------------------------------------------------------------
# 7. Output Files
#------------------------------------------------------------------------------

file mkdir outputs

write_hdl > outputs/${DESIGN_NAME}_${ADD_ON}.vg

write_sdf > outputs/${DESIGN_NAME}_${ADD_ON}.sdf

write_sdc > outputs/${DESIGN_NAME}_${ADD_ON}.sdc

#------------------------------------------------------------------------------
# 8. Finish
#------------------------------------------------------------------------------

puts "============================================================"
puts "GENUS SYNTHESIS COMPLETED"
puts "Design: $DESIGN_NAME"
# puts "Max Logic Delay: $TMAX ns"
puts "============================================================"
