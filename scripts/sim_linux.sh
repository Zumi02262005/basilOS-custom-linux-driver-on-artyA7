#!/usr/bin/env bash
# sim_linux.sh - boot Linux on a SIMULATED VexRiscv SoC (Verilator), no board needed.
#
# Useful in Phase 1 to see the whole boot chain (BIOS -> OpenSBI -> kernel -> login)
# on the laptop alone, e.g. while the Arty is in a drawer. It is slow: the Verilator
# build takes a few minutes and Linux takes 10+ minutes to reach the login prompt.
# Needs the prebuilt Linux images in $LOL_DIR/images (scripts/use_prebuilt.sh).
# Log in as root; quit with Ctrl-C.
set -euo pipefail
source "$(dirname "$0")/env.sh"
litex_venv
cd "$LOL_DIR"
for f in Image opensbi.bin rv32.dtb; do
	[ -f "images/$f" ] || { echo "images/$f missing: run scripts/use_prebuilt.sh first"; exit 1; }
done
# %TODO(P1): while it boots, match each block of output to a stage of the boot chain
#   (LiteX BIOS, OpenSBI, kernel, init) and write the boundaries in your notebook.
./sim.py "$@"
