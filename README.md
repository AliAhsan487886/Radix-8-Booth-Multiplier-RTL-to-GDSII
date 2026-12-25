# Radix-8 Booth Multiplier — RTL to GDSII

**SystemVerilog · Digital ASIC Design · Cadence Xcelium / Genus / Innovus / Tempus**

This project documents the implementation of an unsigned 8-bit Radix-8 Booth multiplier with a 16-bit product, developed as part of my VLSI Design coursework. I worked through the ASIC flow from RTL simulation and logic synthesis to floorplanning, power planning, placement, clock tree synthesis, routing, gate-level verification, static timing and static IR-drop analysis.

What I found particularly valuable was debugging actual design issues: fixing RTL errors, correcting illegal standard-cell placement, resolving a routing violation, evaluating reset-removal timing and comparing synthesis with physical implementation. The repository contains the code, design flow, selected simulation and timing evidence, and implementation screenshots.

![Final routed multiplier layout in Innovus](docs/images/final-routed-layout.png)

*Final routed layout of the multiplier in Cadence Innovus. Local machine identifiers were removed from the screenshot.*

## Project results

| Specification / result | Value |
| :--- | ---: |
| Top module | `booth8_top` |
| Arithmetic | 8-bit × 8-bit unsigned |
| Product width | 16 bits |
| Radix-8 accumulation iterations | 3 |
| Target clock period / frequency | 10 ns / 100 MHz |
| Post-route functional cell area | 603.972 µm² |
| Post-route functional instances | 229 |
| Total instances including fillers | 430 |
| Innovus setup / hold slack | +5.396 ns / +0.064 ns |
| Tempus setup / hold slack after constraint correction | +5.398 ns / +0.064 ns |
| Estimated post-route total power | 21.35350 µW |
| Worst static VDD drop | 18 µV (0.018 mV) |
| Final Innovus DRC / connectivity checks | 0 violations / 0 problems |
| Archived RTL and SDF test products | 3/3 matched |

These are archived educational EDA results, not measured silicon data or fabrication signoff. See [limitations](#scope-and-limitations) and the [measured-results index](reports/results.csv) for qualifications and source reports.

## Design architecture

The controller sequences the datapath through **Idle → Load → Booth8Step (three iterations) → Done → Idle**. The datapath takes an overlapping four-bit recoding window, selects 0, ±A, ±2A, ±3A or ±4A, shifts the signed partial product by three times the iteration index, and accumulates it. The final product is valid when `done_o` is asserted.

![Controller and datapath block diagram](docs/images/architecture.png)

[Editable architecture diagram](docs/architecture.drawio)

| Source | Function |
| :--- | :--- |
| [`rtl/booth8_top.sv`](rtl/booth8_top.sv) | FSM, load/step controls and iteration counter |
| [`rtl/booth8_datapath.sv`](rtl/booth8_datapath.sv) | Registers, recoding, partial-product selection, sign extension, shifting and accumulation |
| [`tb/tb_booth8_top.sv`](tb/tb_booth8_top.sv) | Original RTL stimulus and state/product monitoring |
| [`tb/tb_booth8_top_gl.sv`](tb/tb_booth8_top_gl.sv) | Original gate-level testbench with optional SDF annotation |
| [`tb/tb_booth8_exhaustive.sv`](tb/tb_booth8_exhaustive.sv) | Added self-checking testbench for all unsigned eight-bit operand pairs |

| Signal | Direction | Width | Description |
| :--- | :--- | ---: | :--- |
| `clk_i` | Input | 1 | Clock |
| `rst_ni` | Input | 1 | Active-low asynchronous reset |
| `start_i` | Input | 1 | Request accepted in Idle |
| `a_i`, `b_i` | Input | 8 each | Unsigned operands; keep valid through Load |
| `product_o` | Output | 16 | Accumulated product, valid at Done |
| `busy_o` | Output | 1 | High outside Idle |
| `done_o` | Output | 1 | Completion flag |

Although the RTL declares a width parameter, the controller has a fixed three-step sequence. The documented project configuration is eight-bit unsigned multiplication.

## ASIC implementation flow
```mermaid
flowchart LR
    A["SystemVerilog RTL"] --> B["RTL simulation (Xcelium)"]
    B --> C["Logic synthesis (Genus)"]
    C --> D["Floorplan, pins and power network (Innovus)"]
    D --> E["Placement and CTS"]
    E --> F["Routing, RC extraction and physical verification"]
    F --> G["Static timing analysis (Tempus)"]
    C --> H["Post-synthesis gate-level simulation"]
    F --> I["Post-implementation gate-level simulation"]
    F --> J["Power and static rail analysis"]
    F --> K["Design-only GDSII export"]
    G --> L["Results and limitations"]
    H --> L
    I --> L
    J --> L
    K --> L
```

| Flow stage | Tools / methods |
| :--- | :--- |
| RTL verification | SystemVerilog, Xcelium 24.09, SimVision |
| Synthesis | Genus 25.14, SDC, Tcl, gate-level netlist |
| Physical design | Innovus 25.14, MMMC, power network, placement, CTS, routing, extraction |
| Timing analysis | Tempus 25.14, setup, hold, recovery/removal, timing-check coverage |
| Gate-level simulation | Xcelium/SimVision, SDF annotation |
| Power analysis | Innovus/Voltus static power and rail analysis |
| Automation | Linux, Tcl, Bash |

## Functional verification and SDF simulation

| Operand A | Operand B | Product (hex) | RTL | Synthesis GLS | Implementation GLS |
| ---: | ---: | ---: | :---: | :---: | :---: |
| 13 | 11 | 008F | Match | Match | Match |
| 255 | 255 | FE01 | Match | Match | Match |
| 128 | 2 | 0100 | Match | Match | Match |

The archived simulations matched the expected products and both gate-level runs matched all 18 printed samples. The final RTL display occurs before the nonblocking state update; the final product is present in that sample, while the corresponding Done assertion is visible in GLS.

| Selected measurement | Post-synthesis | Post-implementation |
| :--- | ---: | ---: |
| Settled clock-to-output bus delay (FF01 transition) | 290 ps | 260 ps |
| SDF path-delay annotation | 665/665 (100%) | 676/676 (100%) |
| SDF timing-check annotation | 184/332 (55.42%) | 295/332 (88.86%) |

| Post-synthesis | Post-implementation |
| :---: | :---: |
| ![Post-synthesis waveform](docs/images/gls-post-synthesis.png) | ![Post-implementation waveform](docs/images/gls-post-implementation.png) |

The 30 ps reduction is for a selected output-bus transition, not a reduction of the entire design's critical-path delay. The post-implementation annotation reported 37 warnings; timing-check coverage is not complete.

Evidence: [RTL samples](reports/rtl/printed_output.txt) · [synthesis GLS samples](reports/gate_level_simulation/post_synthesis_output.txt) · [implementation GLS samples](reports/gate_level_simulation/post_implementation_output.txt) · [annotation summaries](reports/gate_level_simulation/).

The repository also contains an independent Python arithmetic model and a new self-checking HDL testbench. The model was checked against all 65,536 unsigned input pairs while preparing this repository. **The new HDL exhaustive testbench has not been run**; it is provided for future verification with an installed simulator.

## Synthesis vs physical implementation

| Metric | Genus | Innovus post-route | Change |
| :--- | ---: | ---: | ---: |
| Functional cell area | 586.188 µm² | 603.972 µm² | +3.03% |
| Functional instances | 218 | 229 | +11 |
| Setup worst slack | +5.7374 ns | +5.396 ns | −0.3414 ns |
| Setup TNS | 0 ns | 0 ns | — |
| Hold worst slack | Not reported | +0.064 ns | — |
| Estimated total power | 21.5536 µW | 21.35350 µW | −0.93% |

Genus mapped the design to 37 sequential and 181 combinational cells. The area increased after physical implementation; interconnect parasitics, buffering and implementation timing models also changed the estimated setup margin. Power values are tool estimates, not a controlled silicon comparison.

| Physical design parameter | Result |
| :--- | ---: |
| Die dimensions | 36.00 × 32.68 µm |
| Core dimensions | 30.80 × 27.36 µm |
| Signal pins | 37 |
| Functional instances / fillers | 229 / 201 |
| Final Innovus DRC | 0 violations |
| Final connectivity | No problems or warnings |

![Floorplan with pin assignment and VDD/VSS network](docs/images/floorplan-power-grid.png)

Evidence: [Genus QoR](reports/synthesis/qor.rpt) · [Genus timing](reports/synthesis/timing.rpt) · [Innovus area](reports/physical_design/final_area.rpt) · [post-route timing](reports/physical_design/postroute_timing_summary.txt) · [DRC](reports/physical_design/drc.rpt) · [connectivity](reports/physical_design/connectivity.rpt).

## Power and static rail analysis

| Metric | Recorded value |
| :--- | ---: |
| Nominal VDD | 0.900000 V |
| Minimum static VDD | 0.899982 V |
| Worst static VDD drop | 18 µV |
| Internal power | 17.22038 µW |
| Switching power | 4.11980 µW |
| Leakage power | 0.01332 µW |
| Total estimated power | 21.35350 µW |
| Rail points above 0.855 V | 1,269/1,269 |
| Static rail check | Pass at 0.810 V limit |

![Static VDD IR-drop visualization](docs/images/static-ir-drop.png)

The recorded static power analysis used 0.9 V nominal VDD and a default input/sequential activity of 0.2 without an activity file. Heat-map colours show relative voltage ranges, not necessarily a limit violation.

Evidence: [final power](reports/physical_design/final_power.rpt) · [rail analysis](reports/physical_design/static_ir_drop.txt).

## Static timing and design debugging

Tempus initially found 37 asynchronous reset-removal checks with negative slack. Several repeater candidates were evaluated without insertion; none met both early timing and transition requirements. The archived correction set a 1 ns minimum input-arrival delay, after which the setup and hold reports showed positive slack.

| Tempus result | Before correction | After correction |
| :--- | ---: | ---: |
| Setup worst slack | +5.398 ns | +5.398 ns |
| Minimum-delay worst slack | −0.040 ns (removal) | +0.064 ns (hold) |
| Removal violations | 37 | 0 |
| Pulse-width checks untested | — | 37 |

**This is a constraint correction, not a physical buffer insertion.** It is valid only if the external interface guarantees the 1 ns earliest arrival. If it does not, the reset path requires appropriate synchronization or a real physical timing solution.

| Issue | Resolution |
| :--- | :--- |
| Undeclared reset identifier | Corrected `Rst_ni` to `rst_ni` |
| Duplicate product output driver | Retained a single accumulator-to-output assignment |
| Redundant product register | Removed redundant storage |
| Illegal double-height cell placement | Restricted unsuitable cell variants in Innovus |
| Post-route analysis required OCV | Enabled OCV and CPPR |
| Residual Metal1 routing short | Routing ECO, filler reinsertion and re-verification |
| Reset-removal timing | Evaluated buffer candidates and documented conditional input timing correction |

See [engineering notes](docs/engineering-notes.md), [before-fix hold](reports/sta/before_fix_hold.rpt), [after-fix setup](reports/sta/after_fix_setup.rpt), [after-fix hold](reports/sta/after_fix_hold.rpt), [violation checks](reports/sta/after_fix_violators.rpt) and [coverage](reports/sta/after_fix_coverage.rpt).

## Repository structure

```text
.
├── rtl/                 # Controller and datapath
├── tb/                  # Original RTL, GLS and added self-checking testbenches
├── constraints/         # Design SDC, archived stage constraints
├── synthesis/           # Genus Tcl
├── physical_design/     # Innovus Tcl, MMMC, pin and power planning
├── sta/                 # Tempus analysis and conditional timing correction
├── scripts/             # RTL and GLS launch scripts
├── reports/             # Sanitized run evidence and results index
├── docs/                # Architecture, implementation images, methodology
├── tools/               # Arithmetic model and public-tree audit
├── Makefile
├── NOTICE.md
├── .gitignore
└── README.md
```

## Running the project

From the repository root:

```bash
make model              # Python arithmetic model; no EDA license needed
make rtl                # Original Xcelium testbench
make rtl-selfcheck      # Added self-checking representative tests
make rtl-exhaustive     # Added 65,536-pair HDL testbench
```

An optional Icarus Verilog launch path is included: `make rtl SIM=iverilog`. Simulator-dependent commands require a suitable installed simulator and have not been rerun as part of public packaging.

For the ASIC stages, configure the authorized tools and local technology inputs, then use the [reproduction guide](docs/reproduction.md). The repository preserves the design flow but is not a complete PDK or one-command fabrication build.

## Scope and limitations

- The recorded design-only GDSII export did not include a standard-cell GDS merge. The binary GDS file is intentionally excluded from this public repository.
- Netlists, SDFs, extraction databases, licensed PDK files and any private logs must be regenerated locally and are not distributed here.
- The historical RC configuration combined GPDK045 extraction data with a 28 nm-named capacitance table, and Innovus warned that the process node was not set. The reproduction flow therefore requires explicitly selected compatible local RC files.
- The recorded setup/hold results after the reset correction depend on external input timing assumptions. The corrected timing session has not been reproduced on a fresh database in this packaging task.
- SDF timing-check annotation and pulse-width coverage were incomplete; independent LVS, foundry-level DRC/antenna checks, dynamic rail and electromigration signoff were not demonstrated.
- The public scripts were adapted to this folder structure. Bash syntax, Tcl structural completeness, the independent arithmetic model and repository integrity were checked, but no licensed Cadence run or new HDL simulation was performed here.

## Author and attribution

**Ali Ahsan** — Electrical Engineering, VLSI Design coursework.

Interests: digital IC design, physical design, static timing analysis, ASIC implementation and semiconductor engineering.

See [attribution and redistribution](NOTICE.md). This archive does not include third-party licenses, proprietary technology collateral or private machine configuration.
