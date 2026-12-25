# Reproduction guide

The repository is a curated record of the original D7 coursework. The archived reports were produced in Cadence. The launch scripts and paths below were adapted for this public layout; they were not re-executed with licensed EDA software in the packaging environment.

## 1. Local prerequisites

Install and configure authorized Cadence Xcelium, Genus, Innovus and Tempus (and the rail-analysis capability for the static IR stage). The tool setup and license configuration are private and must remain outside Git.

Obtain the approved technology collateral from your institution or authorized provider. The flow expects these private local references:

```text
local/technology/
├── lib/
│   ├── slow_vdd1v0_basicCells.lib
│   ├── fast_vdd1v0_basicCells.lib
│   └── slow_vdd1v0_basicCells.v    # timing-capable simulation cell model
├── lef/
│   ├── gsclib045_tech.lef
│   └── gsclib045_macro.lef
└── rc/                             # mutually compatible authorized RC files
```

Use the exact approved files or adapt the script paths if your library uses different names. The entire `local/` directory is excluded from Git. No technology files are bundled.

Before implementing, export `D7_CAP_TABLE` and `D7_QRC_TECH` with **absolute paths** to compatible files on your own machine. The archived 28 nm-named capacitance table and GPDK045 extraction setup were not confirmed to be mutually consistent; the live script deliberately does not select them automatically.

Optional: set `D7_CELL_MODEL` to the approved timing-capable Verilog library and `D7_STREAM_MAP` to an authorized GDS stream mapping file. Do not put proprietary data or license information in files tracked by Git.

## 2. RTL simulation

```bash
make model
make rtl
make rtl-selfcheck
# Optional larger test:
make rtl-exhaustive
```

The original testbench checks three archived cases by printed output. The new self-checking testbench detects mismatches with an assertion and includes a completion timeout. The Python model independently verifies the arithmetic for all input pairs; it is not an HDL simulation.

Outputs are created under `build/rtl/`, outside tracked evidence.

## 3. Genus synthesis

```bash
make synth
```

Run from the root. The Makefile invokes Genus from `synthesis/`; the Tcl creates local `outputs/` and `reports/`, reads the RTL and design SDC, and writes mapped Verilog, SDC, SDF and synthesis reports.

The archived design SDC includes a 1 ns minimum input-arrival assumption for reset and data/control inputs. Review and validate this timing with your real external interface. Do not substitute that value merely to eliminate a violation.

The three `constraints/archive_*.sdc` files are preserved reference constraints, not additional constraints to apply simultaneously.

## 4. Innovus physical implementation

With the compatible RC environment variables and approved LEF/Liberty files supplied locally:

```bash
make pnr
```

The adapted Innovus script copies the locally generated synthesis netlist/SDC, adds the recorded unsuitable-cell restriction, reads the MMMC view, performs floorplanning, pin assignment, VDD/VSS planning, placement, CTS, routing, extraction, fillers, and verification. Review each stage and any errors before proceeding.

In an open Innovus session where the design has been loaded, use the interactive finalization procedures only as appropriate:

```tcl
source innovus_finalization.tcl

# Only if the recorded residual routing problem actually exists:
# d7_repair_drc

check_drc
check_connectivity -type all
# Verify geometry, then extract and generate local post-route outputs:
d7_export

# Run static rail analysis with approved data:
# d7_static_ir
```

A clean rerun can differ from the archived results, particularly with corrected RC settings. Do not blindly rerun the DRC repair procedure on clean geometry. `d7_export` saves the `postRoute_rc` design database and produces post-route netlist/SDF files. Optional design-only GDS export requires a supplied `D7_STREAM_MAP`; it does not merge the standard-cell GDS. Generated artifacts remain private.

## 5. Gate-level simulations

```bash
make gls
```

The shell wrapper runs synthesis GLS without SDF, synthesis GLS with SDF and implementation GLS with SDF, in separate local directories. Requires the mapped netlist/SDF, post-route netlist/SDF, and the timing-capable cell simulation model. Inspect the SDF annotation and timing warnings in addition to product values.

## 6. Tempus

```bash
make sta
```

The script loads the locally extracted Innovus database and generates setup, hold, clock, constraint and coverage reports under `physical_design/tempus_reports/`. The archived Tempus version rejected `time_design -post_route`; the public script relies on the supported report commands, not an invalid summary invocation.

If the actual external interface guarantees a 1 ns minimum arrival and the restored constraint set lacks that assumption, explicitly opt in by setting `D7_CONFIRM_MIN_INPUT_1NS=1` **before** launching Tempus. Inside the active session, after restoring timing data:

```tcl
source ../sta/apply_min_input_delay.tcl
```

This is the archived constraint correction, not a physical buffer ECO. If the assumption is not guaranteed, investigate reset-release synchronization or physical repair instead; do not relax timing to report a pass.

## 7. Publication hygiene

Run `make audit` before committing. The check flags known sensitive identifiers,
raw tool artifacts and several common credential patterns. It is an aid, not a
substitute for inspecting the files you intend to push. Ordinary Git ignore
rules do not protect already-tracked files. Keep the archive of raw university
and tool-run material private and publish only this curated repository after
you confirm redistribution permission.
