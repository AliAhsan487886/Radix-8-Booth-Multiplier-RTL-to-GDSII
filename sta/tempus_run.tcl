# Run in a NEW terminal from physical_design/ :
#   tempus -stylus -files ../sta/tempus_run.tcl |& tee tempus.log
# Loads the extracted database created by d7_export in innovus_finalization.tcl.
if {![file exists postRoute_rc]} { error "Generate and verify postRoute_rc in Innovus before STA." }
file mkdir tempus_reports
read_db -physical_data postRoute_rc

report_analysis_coverage                                   > tempus_reports/coverage.rpt
report_constraint -all_violators                           > tempus_reports/all_violators.rpt
report_timing -late  -max_paths 10                         > tempus_reports/setup_late.rpt
report_timing -early -max_paths 10                         > tempus_reports/hold_early.rpt
report_clocks                                              > tempus_reports/clocks.rpt

# The archived Tempus version rejected time_design -post_route; use report_timing above.

puts "\n===== TEMPUS: SETUP (late) worst path ====="
report_timing -late  -max_paths 1
puts "\n===== TEMPUS: HOLD (early) worst path ====="
report_timing -early -max_paths 1
puts "\n===== TEMPUS: violations list ====="
report_constraint -all_violators
puts "\n=== Tempus reports are in tempus_reports/ ==="
# leave the session open for GUI screenshots:  gui_show
