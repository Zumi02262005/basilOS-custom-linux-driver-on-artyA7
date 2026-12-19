#!/usr/bin/env bash
# check_build_host.sh - is this Linux boot ready for Phase 1? Prints one line per check.
# Safe to run any time; changes nothing. Copy the versions into docs/BUILD_GUIDE.md.
source "$(dirname "$0")/env.sh"
fail=0
ok()   { printf '  [ ok ] %-26s %s\n' "$1" "$2"; }
bad()  { printf '  [FAIL] %-26s %s\n' "$1" "$2"; fail=1; }
warn() { printf '  [warn] %-26s %s\n' "$1" "$2"; }
have() { command -v "$1" >/dev/null 2>&1; }

echo "Build host: $(. /etc/os-release; echo "$PRETTY_NAME"), kernel $(uname -r)"
echo "Tools"
# tool:version-flag (each tool spells it differently)
for tv in git:--version make:--version gcc:--version dtc:--version verilator:--version \
          openFPGALoader:-V picocom:--help; do
	t="${tv%%:*}"; v="${tv#*:}"
	if have "$t"; then ok "$t" "$("$t" "$v" 2>&1 | grep -m1 -iE 'version|[0-9]+\.[0-9]+' || echo installed)"
	else bad "$t" "missing (setup_build_host.sh)"; fi
done
# OpenOCD is only a fallback (make.py --load); program_fpga.sh uses openFPGALoader.
if have openocd; then ok "openocd (optional)" "$(openocd --version 2>&1 | head -n1)"
else warn "openocd (optional)" "missing: sudo apt install openocd (only for make.py --load)"; fi
# Buildroot and Kbuild break on paths with spaces.
case "$REPO" in *" "*) bad "repo path" "\"$REPO\" has spaces: move it (docs/PHASE1.md 1c)";; *) ok "repo path" "$REPO";; esac
if have riscv64-unknown-elf-gcc; then ok "riscv64-unknown-elf-gcc" "$(riscv64-unknown-elf-gcc --version | head -n1)"
else bad "riscv64-unknown-elf-gcc" "missing: the BIOS can't be built"; fi

echo "LiteX"
if [ -f "$LITEX_VENV/bin/activate" ]; then
	source "$LITEX_VENV/bin/activate"
	ok "venv" "$LITEX_VENV ($(python3 --version))"
	if python3 -c "import litex, litex_boards, migen" 2>/dev/null; then
		ok "litex python modules" "$(git -C "$LITEX_DIR/litex" rev-parse --short HEAD 2>/dev/null || echo installed)"
	else bad "litex python modules" "import failed: re-run litex_setup.py --install in the venv"; fi
	have litex_term && ok "litex_term" "$(command -v litex_term)" || bad "litex_term" "missing"
else
	bad "venv" "$LITEX_VENV not found"
fi
[ -x "$LOL_DIR/make.py" ] && ok "linux-on-litex-vexriscv" "$(git -C "$LOL_DIR" rev-parse --short HEAD)" \
	|| bad "linux-on-litex-vexriscv" "$LOL_DIR missing"

echo "Board access"
id -nG "${USER:-$(id -un)}" | grep -qw dialout && ok "dialout group" "yes" || bad "dialout group" "no: reboot after setup (see docs/PHASE1.md 1b)"
if [ -e "$SERIAL_PORT" ]; then ok "serial port" "$SERIAL_PORT"
else warn "serial port" "$SERIAL_PORT not present (board unplugged? try: ls /dev/ttyUSB*)"; fi
if have openFPGALoader; then
	if openFPGALoader --detect -b "$OFL_BOARD" 2>/dev/null | grep -qi xc7a100t; then ok "JTAG" "xc7a100t detected"
	else warn "JTAG" "no xc7a100t found (board unplugged, or udev rules not loaded)"; fi
fi

echo "Handoff folder (shared with the Windows boot)"
if [ -d "$HANDOFF_DIR" ] && [ -w "$HANDOFF_DIR" ]; then ok "HANDOFF_DIR" "$HANDOFF_DIR ($(findmnt -no FSTYPE --target "$HANDOFF_DIR"))"
elif [ -d "$(dirname "$HANDOFF_DIR")" ]; then warn "HANDOFF_DIR" "$HANDOFF_DIR doesn't exist yet: mkdir -p it (parent is there)"
else bad "HANDOFF_DIR" "$HANDOFF_DIR not reachable: mount the shared partition/USB (docs/PHASE1.md)"; fi

echo
[ "$fail" = 0 ] && echo "All required checks passed." || echo "Some checks failed (see above)."
exit "$fail"
