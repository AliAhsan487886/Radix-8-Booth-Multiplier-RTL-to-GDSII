# Public-repository adaptation of historical run_innovus.tcl.
# See docs/reproduction.md for interactive finalization and timing assumptions.
#######################################################################
#  Innovus implementation flow : booth8_top  (Radix-8 Booth multiplier)
#  Run from the physical_design/ folder.
#  Based on the counter's runPnR.tcl. Changes for this design:
#    - names (netlist, top cell, view, pins.io)
#    - core margins 2.5 um, utilisation 0.7 (same as the counter)
#    - no scan DEF / scan reorder (no scan chains were inserted in Genus)
#    - timing reports after each stage for the results table
#    - IMPORTANT: the SDC must contain  set_dont_use [get_lib_cells {*/HOLDX* */BUFX2 */BUFX4}]
#      (BUFX2 is a double-height cell: Innovus could not legalise it -> overlaps + DRC shorts)
#  Usage (in the open Innovus window):   source innovus_implement.tcl
#  or from a terminal:  innovus -stylus -files innovus_implement.tcl -log run_innovus.log
#######################################################################

set DESIGN   booth8_top
set NETLIST  booth8_top_netlist.v
set VIEW     booth8.view

# 0 = just run the flow and record numbers
# 1 = run opt_design after CTS and after routing (negative-slack exercise)
set FIX_NEG_SLACK 0

file mkdir reports

# Stage only locally generated synthesis outputs. These files are gitignored.
foreach path {../synthesis/outputs/booth8_top_netlist.v ../synthesis/outputs/booth8_top_sdc.sdc ../local/technology/lef/gsclib045_tech.lef ../local/technology/lef/gsclib045_macro.lef} {
    if {![file isfile $path]} { error "Missing required local input: $path" }
}
file copy -force ../synthesis/outputs/booth8_top_netlist.v $NETLIST
file copy -force ../synthesis/outputs/booth8_top_sdc.sdc booth8_top_sdc.sdc
set sdc_fd [open booth8_top_sdc.sdc a]
puts $sdc_fd {set_dont_use [get_lib_cells {*/HOLDX* */BUFX2 */BUFX4}]}
close $sdc_fd

#---------------------------------------------------------------------
# 1. Import design
#---------------------------------------------------------------------
set_db init_power_nets  VDD
set_db init_ground_nets VSS
read_mmmc $VIEW
read_physical -lef {../local/technology/lef/gsclib045_tech.lef ../local/technology/lef/gsclib045_macro.lef}
read_netlist $NETLIST -top $DESIGN
init_design

# power.tcl is reused unchanged (connect_global_net VDD / VSS)
source power.tcl

#---------------------------------------------------------------------
# 2. Floorplan and pins
#---------------------------------------------------------------------
create_floorplan -core_margins_by die -site CoreSite -core_density_size 1 0.7 2.5 2.5 2.5 2.5
read_io_file pins.io

#---------------------------------------------------------------------
# 3. Power planning
#---------------------------------------------------------------------
set_db add_rings_skip_shared_inner_ring none
set_db add_rings_avoid_short 1
set_db add_rings_ignore_rows 0
set_db add_rings_extend_over_row 0

add_rings -type core_rings -jog_distance 0.6 -threshold 0.6 -nets {VDD VSS} -follow core \
    -layer {bottom Metal11 top Metal11 right Metal10 left Metal10} \
    -width 0.7 -spacing 0.4 -offset 0.6

add_stripes -block_ring_top_layer_limit Metal11 -max_same_layer_jog_length 0.44 \
    -pad_core_ring_bottom_layer_limit Metal9 -set_to_set_distance 5 \
    -pad_core_ring_top_layer_limit Metal11 -spacing 0.4 -merge_stripes_value 0.6 \
    -layer Metal10 -block_ring_bottom_layer_limit Metal9 -width 0.3 -nets {VDD VSS}

route_special -connect core_pin -layer_change_range {Metal1(1) Metal11(11)} \
    -block_pin_target nearest_target -core_pin_target first_after_row_end -allow_jogging 1 \
    -crossover_via_layer_range {Metal1(1) Metal11(11)} -nets {VDD VSS} -allow_layer_change 1 \
    -target_via_layer_range {Metal1(1) Metal11(11)}

#---------------------------------------------------------------------
# 4. Placement  (scan DEF steps skipped: no scan chains)
#---------------------------------------------------------------------
place_opt_design
write_db placeOpt
catch {time_design -pre_cts}

#---------------------------------------------------------------------
# 5. Clock tree synthesis
#---------------------------------------------------------------------
create_clock_tree_spec
clock_opt_design
write_db postCTSopt
catch {time_design -post_cts}
catch {time_design -post_cts -hold}

if {$FIX_NEG_SLACK} {
    opt_design -post_cts -setup -hold
    catch {time_design -post_cts}
    catch {time_design -post_cts -hold}
}

#---------------------------------------------------------------------
# 6. Routing and extraction
#---------------------------------------------------------------------
set_db route_design_with_timing_driven 1
set_db route_design_with_si_driven 1
set_db design_top_routing_layer Metal11
set_db design_bottom_routing_layer Metal1
set_db route_design_detail_end_iteration 0
set_db route_design_with_timing_driven true
set_db route_design_with_si_driven true
route_design -global_detail
write_db routed

reset_parasitics
extract_rc

# post-route timing needs OCV analysis (otherwise IMPOPT-7027 and no post-route numbers)
set_db timing_analysis_type ocv
set_db timing_analysis_cppr both

catch {time_design -post_route}
catch {time_design -post_route -hold}

if {$FIX_NEG_SLACK} {
    opt_design -post_route -setup -hold
    catch {time_design -post_route}
    catch {time_design -post_route -hold}
}

#---------------------------------------------------------------------
# 7. Fillers and verification
#---------------------------------------------------------------------
add_fillers -base_cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1}
write_db final

catch {check_drc}
catch {check_connectivity -type all}

#---------------------------------------------------------------------
# 8. Reports and outputs for the results table
#---------------------------------------------------------------------
catch {report_power -out_file reports/booth8_power_postroute.rpt}
catch {report_area  -out_file reports/booth8_area_postroute.rpt}
if {[catch {report_timing -max_paths 1 -out_file reports/booth8_timing_postroute.rpt}]} {
    catch {report_timing -max_paths 1 > reports/booth8_timing_postroute.rpt}
}
catch {write_netlist booth8_top_postroute.v}
catch {write_sdc     booth8_top_postroute.sdc}

puts "=== Flow finished. Check innovus.log for WNS/TNS after each time_design ==="

# Optional GDS export and static IR: source innovus_finalization.tcl.
# A technology-approved stream map must be supplied locally. Verify DRC/connectivity first.
