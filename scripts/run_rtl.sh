#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-original}"
case "$MODE" in
    original) TB=tb_booth8_top; PLUS=() ;;
    selfcheck) TB=tb_booth8_exhaustive; PLUS=(+SMOKE) ;;
    exhaustive) TB=tb_booth8_exhaustive; PLUS=() ;;
    *) echo "Usage: $0 {original|selfcheck|exhaustive}" >&2; exit 2 ;;
esac
SIM="${SIM:-xrun}"
mkdir -p "$ROOT/build/rtl/$MODE"
cd "$ROOT/build/rtl/$MODE"
RTL=("$ROOT/rtl/booth8_datapath.sv" "$ROOT/rtl/booth8_top.sv" "$ROOT/tb/$TB.sv")
case "$SIM" in
    xrun)
        command -v xrun >/dev/null || { echo "Xcelium unavailable; set up your licensed environment." >&2; exit 1; }
        xrun -sv -top "$TB" "${RTL[@]}" -access +rwc -l simulation.log "${PLUS[@]}"
        ;;
    iverilog)
        command -v iverilog >/dev/null || { echo "Icarus Verilog not installed." >&2; exit 1; }
        iverilog -g2012 -s "$TB" -o simulation.vvp "${RTL[@]}"
        vvp simulation.vvp "${PLUS[@]}" | tee simulation.log
        ;;
    *) echo "Unsupported SIM: $SIM (choose xrun or iverilog)" >&2; exit 2 ;;
esac
