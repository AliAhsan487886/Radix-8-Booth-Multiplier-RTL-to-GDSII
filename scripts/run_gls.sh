#!/usr/bin/env bash
# Adapted from the original Xcelium GLS workflow. Regenerate all outputs locally.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
MODEL="${D7_CELL_MODEL:-$ROOT/local/technology/lib/slow_vdd1v0_basicCells.v}"
command -v xrun >/dev/null || { echo "Licensed Xcelium installation required." >&2; exit 1; }
[[ -f "$MODEL" ]] || { echo "Supply an approved timing-capable Verilog cell model (D7_CELL_MODEL)." >&2; exit 1; }
MODEL="$(realpath "$MODEL")"
run_stage() {
    local stage="$1" netlist="$2" sdf="$3" tag="$4"
    shift 4
    [[ -s "$netlist" && -s "$sdf" ]] || { echo "Missing generated netlist/SDF for $stage" >&2; exit 1; }
    local work="$ROOT/build/gls/$stage/$tag"
    mkdir -p "$work"
    cp "$sdf" "$work/delays.sdf"
    (
        cd "$work"
        xrun -timescale 1ns/10ps -sv -top tb_booth8_top "$netlist" "$ROOT/tb/tb_booth8_top_gl.sv" \
            -v "$MODEL" -access +rwc -mess "$@" -l simulation.log
    )
}
SYN="$ROOT/synthesis/outputs"
IMP="$ROOT/physical_design/impl_out"
run_stage synthesis "$SYN/booth8_top_netlist.v" "$SYN/booth8_top_delays.sdf" nosdf
run_stage synthesis "$SYN/booth8_top_netlist.v" "$SYN/booth8_top_delays.sdf" sdf -define SDF_TEST +sdf_verbose
run_stage implementation "$IMP/booth8_top_netlist.v" "$IMP/delays.sdf" sdf -define SDF_TEST +sdf_verbose
