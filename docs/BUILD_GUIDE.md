# basilOS: build guide

Exact commands to rebuild everything from a clean machine. Keep it current: if you had to
type something not written here, add it.

## 0. Build host
Native Ubuntu 24.04 on the laptop's Linux boot for LiteX and Buildroot; Vivado on its Windows boot.
Walkthrough with explanations: docs/PHASE1.md.
    ./scripts/setup_build_host.sh        # Linux boot
    ./scripts/check_build_host.sh        # everything "ok"?
    # Vivado ML Standard: Windows installer from AMD; set VIVADO in windows/build_bitstream.bat
    # Shared folder for both boots: set HANDOFF_DIR in scripts/env.sh (Fast Startup off in Windows)

## 1. Gateware + BIOS + device tree
    ./scripts/build_gateware.sh          # Linux: make.py (no --build), export to $HANDOFF_DIR/<board>
    # Windows: double-click $HANDOFF_DIR\<board>\build_bitstream.bat
    ./scripts/import_bitstream.sh        # Linux: .bit + timing reports back
    # outputs: build/<board>/gateware/<board>.bit, csr.json, csr.csv, <board>.dts, images/rv32.dtb

## 2. Linux images (Buildroot)
    ./scripts/build_linux.sh             # uses buildroot-external/
    # outputs: Image, rootfs.cpio.gz, opensbi.bin
    # Phase 1 only: prebuilt images instead -> ./scripts/use_prebuilt.sh <images.zip> <board.dtb>

## 3. Load and boot (all on the Linux boot)
    ./scripts/program_fpga.sh            # openFPGALoader loads the bitstream (SRAM)
    ./scripts/load_serial.sh             # litex_term --images=images/boot.json /dev/ttyUSB1

## 4. STM32
Open `stm32/` instructions in STM32CubeIDE on the Mac; see stm32/README.md.

## Versions used
| Tool | Version |
| --- | --- |
| Ubuntu (build host) | 24.04.3, kernel 7.0.0-44 |
| Vivado | 2022.2 |
| LiteX (git hash) | 0795032fc |
| linux-on-litex-vexriscv (git hash) | 25a4a02 |
| litex-boards (git hash) | 51a4f958
| RISC-V GCC | 13.2.0 |
| Buildroot | 2026.02.3 |
| Kernel | Phase 2 |
| STM32CubeIDE | 2.3.0 |
