#!/usr/bin/env bash
# setup_build_host.sh - one-time setup of Ubuntu 22.04 (WSL2 or VM) as the build host.
# Read every line before running it: you should be able to say what each one does.
set -euo pipefail
source "$(dirname "$0")/env.sh"

# Build tools for LiteX, Buildroot, kernel modules and simulation.
sudo apt-get update
sudo apt-get install -y \
    build-essential git python3 python3-pip python3-venv \
    libncurses-dev bc bison flex libssl-dev rsync cpio unzip file wget \
    device-tree-compiler u-boot-tools \
    verilator iverilog gtkwave \
    openfpgaloader picocom default-jre \
    qemu-system-misc

# LiteX and its RISC-V GCC, in a Python venv so it doesn't fight the system Python.
python3 -m venv "$HOME/litex-venv"
source "$HOME/litex-venv/bin/activate"
pip install meson ninja cocotb
mkdir -p "$LITEX_DIR" && cd "$LITEX_DIR"
wget -nc https://raw.githubusercontent.com/enjoy-digital/litex/master/litex_setup.py
chmod +x litex_setup.py
./litex_setup.py --init --install
# %TODO(P1): this needs root on some setups; check the README for the current flags.
sudo ./litex_setup.py --gcc=riscv

# The reference project and Buildroot.
[ -d "$LOL_DIR" ]       || git clone https://github.com/litex-hub/linux-on-litex-vexriscv "$LOL_DIR"
[ -d "$BUILDROOT_DIR" ] || git clone https://gitlab.com/buildroot.org/buildroot.git "$BUILDROOT_DIR"
# %TODO(P2): check out the Buildroot release the reference README names, and record it.

echo
echo "Done. Still to do by hand:"
echo "  1. Install Vivado ML Standard on WINDOWS from AMD (Artix-7 only is enough) and set VIVADO_WIN_BAT in scripts/env.sh"
echo "  2. Optional: usbipd-win, only if you want the Arty's USB inside WSL (it then disappears from Windows)"
echo "  3. Apply gateware/upstream_patches.md to $LOL_DIR"
