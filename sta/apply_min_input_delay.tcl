# Historical constraint correction, not a physical buffer ECO.
# Source inside Tempus after read_db only if the interface timing is guaranteed.
# Requires explicit opt-in to avoid silently relaxing timing.
if {![info exists ::env(D7_CONFIRM_MIN_INPUT_1NS)] || $::env(D7_CONFIRM_MIN_INPUT_1NS) ne "1"} {
    error "Confirm the documented 1 ns minimum input arrival assumption first."
}
set_interactive_constraint_modes [all_constraint_modes -active]
set_input_delay -min 1.0 -clock clk_i [get_ports rst_ni]
set_input_delay -min 1.0 -clock clk_i [get_ports {start_i a_i[*] b_i[*]}]
update_timing -full
file mkdir tempus_reports
report_timing -early -max_paths 1 > tempus_reports/after_fix_hold.rpt
report_timing -late -max_paths 1 > tempus_reports/after_fix_setup.rpt
report_constraint -all_violators > tempus_reports/after_fix_violators.rpt
report_analysis_coverage > tempus_reports/after_fix_coverage.rpt
