# Engineering notes

The archived D7 project involved RTL, simulation, logic synthesis, physical implementation and timing investigations. This summary records the significant problems and how they were approached; it is not a new tool run.

## RTL and synthesis

| Observation | Engineering response |
| :--- | :--- |
| Xcelium undeclared identifier `Rst_ni` | SystemVerilog is case-sensitive. The reset sensitivity list was changed to `rst_ni`. |
| Duplicate output drive | One continuous assignment from `acc_q` to `product_o` was retained. The exact original multiple-driver diagnostic was not preserved. |
| Redundant storage | Removed the redundant product register and retained the accumulator output; this was a synthesis observation, not a separate Xcelium compile error. |
| Final RTL samples | The three expected products are found in the archived output; the last print samples before the Done transition. |

See [RTL output](../reports/rtl/printed_output.txt), [area report](../reports/synthesis/area.rpt) and [QoR](../reports/synthesis/qor.rpt).

## Implementation

- An illegal double-height buffer placement caused site/legalization issues. The Innovus SDC restricted `HOLDX*`, `BUFX2` and `BUFX4`.
- Post-route analysis initially needed an OCV timing configuration. OCV and common-path pessimism removal were enabled.
- A Metal1 short remained after routing. The archived interactive process removed fillers, ran a DRC routing ECO with a higher detail-routing iteration limit, restored fillers and repeated DRC/connectivity checks.
- The final design contained 229 functional instances and 201 fillers. The final Innovus reports recorded zero DRC violations and no connectivity problems or warnings.

See [DRC](../reports/physical_design/drc.rpt) and [connectivity](../reports/physical_design/connectivity.rpt).

## Tempus reset-removal investigation

The initial asynchronous reset release produced 37 removal violations, with worst slack −0.040 ns. The archived buffer candidates were evaluated only, not inserted.

| Candidate | Early slack (ns) | Transition slack (ns) | Result |
| :--- | ---: | ---: | :--- |
| BUFX3 | +0.0155 | −0.0459 | Transition failed |
| BUFX6 | −0.0035 | +0.1004 | Removal failed |
| BUFX8 | −0.0056 | +0.1354 | Removal failed |
| BUFX12 | −0.0097 | +0.1736 | Removal failed |

The adopted session used an explicit 1 ns earliest input arrival. That is a valid constraint only with a matching interface guarantee. Without it, these violations require actual reset/timing engineering. After the correction, the archived setup and hold path reports had +5.398 ns and +0.064 ns slack, respectively. The violation report shows no setup/hold paths failing. Recovery/removal were checked, but 37 pulse-width checks were untested.

See [before-fix removal](../reports/sta/before_fix_hold.rpt), [before-fix violators](../reports/sta/before_fix_violators.rpt), [after-fix setup](../reports/sta/after_fix_setup.rpt), [after-fix hold](../reports/sta/after_fix_hold.rpt), [after-fix violators](../reports/sta/after_fix_violators.rpt) and [coverage](../reports/sta/after_fix_coverage.rpt).

## Gate-level timing evidence

The logic-only cell model was replaced with a timing-capable model, and the implementation SDF used recalculated delays. The selected FF01 bus transition settled at 290 ps post-synthesis and 260 ps post-implementation. An intermediate 250 ps marker was not the final settled value. The implementation run still reported 37 SDF annotation warnings due to negative timing limits being clamped to zero. Path annotation was 100% in both runs, but timing-check annotation coverage was 55.42% and 88.86%. Do not confuse the functional test pass with complete timing signoff.

See [GLS evidence](../reports/gate_level_simulation/).

## Remaining technical work

A new independent arithmetic check and optional self-checking RTL testbench have been added to this repository. The arithmetic model was run; the new HDL simulation has not been. A consistent extraction setup and clean repeatable Cadence run, comprehensive timing-check coverage, independent LVS, foundry physical verification and complete rail signoff remain outside the demonstrated coursework scope.
