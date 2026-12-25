# Adapted from the archived synthesis flow; run from synthesis/.
# ============================================
# Genus Synthesis Script
# Design: booth8_top (Radix-8 Booth multiplier)
# ============================================

# ---- Step 1: Set paths ----
file mkdir outputs
file mkdir reports
set_db lib_search_path ../local/technology/lib
set_db init_hdl_search_path ../rtl

# ---- Step 2: Read the standard-cell library ----
if {![file isfile ../local/technology/lib/slow_vdd1v0_basicCells.lib]} {
    error "Provide the approved slow Liberty file under local/technology/lib/."
}
read_libs slow_vdd1v0_basicCells.lib

# ---- Step 3: Read the RTL ----
read_hdl -sv {booth8_datapath.sv booth8_top.sv}

# ---- Step 4: Elaborate the design ----
elaborate booth8_top

# ---- Step 5: Read the constraints ----
read_sdc ../constraints/constraints.sdc

# ---- Step 6: Synthesize ----
set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium
syn_generic
syn_map
syn_opt

# ---- Step 7: Write the outputs ----
write_hdl > outputs/booth8_top_netlist.v
write_sdc > outputs/booth8_top_sdc.sdc
write_sdf -timescale ns -nonegchecks -recrem split -edges check_edge -setuphold split > outputs/booth8_top_delays.sdf

# ---- Step 8: Reports ----
report_timing > reports/report_timing.rpt
report_power  > reports/report_power.rpt
report_area   > reports/report_area.rpt
report_qor    > reports/report_qor.rpt
report_gates  > reports/report_gates.rpt
report_clocks > reports/report_clocks.rpt

exit
