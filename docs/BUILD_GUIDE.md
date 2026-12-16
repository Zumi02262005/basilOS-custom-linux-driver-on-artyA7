# basilOS: build guide

Exact commands to rebuild everything from a clean machine. Keep it current: if you had to
type something not written here, add it.

## 0. Build host
WSL2 Ubuntu 22.04 on the Windows laptop for LiteX and Buildroot; Vivado installed natively on Windows.
    ./scripts/setup_build_host.sh        # in WSL
    # Vivado ML Standard: Windows installer from AMD; set VIVADO_WIN_BAT in scripts/env.sh

## 1. Gateware + BIOS + device tree
    ./scripts/build_gateware.sh          # make.py in WSL (no --build), then Windows Vivado via cmd.exe
    # outputs: build/jc_arty/gateware/jc_arty.bit, csr.json, csr.csv, jc_arty.dts/.dtb

## 2. Linux images (Buildroot)
    ./scripts/build_linux.sh             # uses buildroot-external/
    # outputs: Image, rootfs.cpio, opensbi.bin

## 3. Load and boot
    ./scripts/program_fpga.sh            # Windows Vivado loads the bitstream (SRAM)
    ./scripts/export_to_windows.sh images
    # Windows PowerShell: cd C:\arty_build\images ; litex_term --images=boot.json COM<n>

## 4. STM32
Open `stm32/` instructions in STM32CubeIDE on the Mac; see stm32/README.md.

## Versions used
| Tool | Version |
| --- | --- |
| Vivado | %TODO |
| LiteX (git hash) | %TODO |
| linux-on-litex-vexriscv (git hash) | %TODO |
| Buildroot | %TODO |
| Kernel | %TODO |
| STM32CubeIDE | %TODO |
