# D7 VLSI: historical interactive finalization translated into callable Tcl procedures.
# Not newly run or validated. Source from physical_design/ after the main flow.
# Only call d7_repair_drc if an actual residual DRC short exists with fillers present.
# Inspect tool outputs at each phase; never overwrite archived evidence.
proc d7_repair_drc {} {
    delete_filler
    set_db route_design_detail_end_iteration 20
    route_eco -fix_drc
    check_drc
    add_fillers -base_cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1}
    check_drc
    check_connectivity -type all
}
# After verifying geometry, run RC extraction/timing and write exports.
proc d7_export {} {
    reset_parasitics
    extract_rc
    set_db timing_analysis_type ocv
    set_db timing_analysis_cppr both
    time_design -post_route
    time_design -post_route -hold
    write_db -rc_extract -def postRoute_rc
    file mkdir impl_out
    write_netlist impl_out/booth8_top_netlist.v -exclude_insts_of_cells {FILL1 FILL2 FILL4 FILL8 FILL16 FILL32 FILL64}
    write_sdf -view wc -recompute_delay_calc impl_out/delays.sdf
    # Never distribute a technology map or GDS without permission.
    if {[info exists ::env(D7_STREAM_MAP)] && [file isfile $::env(D7_STREAM_MAP)]} {
        write_stream booth8_top.gds -lib_name DesignLib -unit 2000 -mode all -map_file [file normalize $::env(D7_STREAM_MAP)]
        puts "Design-only GDS exported; no standard-cell GDS merge is performed here."
    } else {
        puts "GDS export skipped; supply an approved D7_STREAM_MAP to enable it."
    }
}
# Rail phase: commands from innovus.cmd3; confirm PDK and RC inputs before rerunning.
proc d7_static_ir {} {
    if {![info exists ::env(D7_QRC_TECH)] || ![file isfile $::env(D7_QRC_TECH)]} {
        error "Supply the approved D7_QRC_TECH file."
    }
    set_db power_method static
    set_db power_view wc
    set_db power_corner max
    set_db power_write_db true
    set_db power_write_static_currents true
    set_db power_honor_negative_energy true
    set_db power_ignore_control_signals true
    connect_global_net VDD -type pg_pin -pin_base_name VDD -inst_base_name *
    connect_global_net VSS -type pg_pin -pin_base_name VSS -inst_base_name *
    connect_global_net VDD -type tie_hi 
    connect_global_net VSS -type tie_lo 
    connect_global_net VDD -type tie_hi -pin_base_name VDD -inst_base_name *
    connect_global_net VSS -type tie_lo -pin_base_name VSS -inst_base_name *
    set_power_output_dir -reset
    set_power_output_dir ./run1
    set_default_switching_activity -reset
    set_default_switching_activity -input_activity 0.2 -period 10.0ns
    read_activity_file -reset
    set_power -reset
    set_dynamic_power_simulation -reset
    report_power -rail_analysis_format VS -out_file ./run1/booth8_top.rpt
    set_rail_analysis_config -method era_static -power_switch_eco false -write_movies false -write_voltage_waveforms false -accuracy xd -analysis_view wc -process_techgen_em_rules false -enable_rlrp_analysis false -extraction_tech_file [file normalize $::env(D7_QRC_TECH)] -voltage_source_search_distance 50 -ignore_shorts false -enable_mfg_effects false -report_via_current_direction false
    write_power_pads -net VDD -voltage_source_file booth8_top.pp
    set_pg_nets -net VDD -voltage 0.9 -threshold 0.81
    set_power_data -reset
    set_power_data -format current -scale 1 run1/static_VDD.ptiavg
    set_power_pads -reset
    set_power_pads -net VDD -format xy -file booth8_top.pp
    set_package -reset
    set_package -spice_model_file {} -mapping_file {}
    set_net_group -reset
    set_advanced_rail_options -reset
    report_rail -type net -results_directory ./run1 VDD
}
# Source this file, inspect design, and call relevant procedures individually.
# d7_repair_drc / d7_export / d7_static_ir
