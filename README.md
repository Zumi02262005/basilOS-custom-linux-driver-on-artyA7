# basilOS: code scaffolds

basilOS is JC's custom Linux distro for the Arty A7-100T, themed green, yellow and purple
(palette in `docs/STYLE.md`). Scaffolds for the project: LiteX + VexRiscv + OpenSBI + Buildroot Linux,
an SPI "mailbox" peripheral fed by an STM32F767ZI, your own kernel driver, and a CSV logger.

The method, tools and phase order are in the methodology doc
(https://claude.ai/artifact/Hib64pYYmrhDthpBNXBGuc). What to read for each phase is in the
learning plan (https://claude.ai/artifact/15moSiCGhC3aopcDHw7Scs).

## The %TODO convention

Every place where you write the code yourself is marked `%TODO`, followed by a short hint.
Boilerplate (includes, registration, build glue) is already there, so the TODOs are the
parts worth learning. Some TODOs are tagged with a phase, e.g. `%TODO(P4d)`.

List what is left:

    ./scripts/check_todos.sh            # all TODOs, grouped by file
    ./scripts/check_todos.sh driver/    # only one folder

When a TODO is done, delete the marker. Don't leave a `%TODO` in code that "works".

## Layout

| Folder | What | Phase |
| --- | --- | --- |
| docs/ | SRS, ICD, SDD, test plan, build guide, Phase 1 walkthrough, basilOS style sheet | 0 onward |
| common/ | `mailbox_frame.h`: the SPI frame layout, shared by STM32, driver and logger | 3, 4 |
| phase0/csv_parse/ | Warm-up C program: parse a CSV line into a struct, Makefile | 0 |
| scripts/ | Build-host setup, gateware/Linux build, export to Windows, load, SD card, TODO check | 1 onward |
| windows/ | Windows-boot side: build_bitstream.bat (Vivado batch build), JTAG fallback .tcl | 1 onward |
| gateware/ | LiteX target for your board, Pmod VGA + mailbox pin extensions, mailbox core, simulation | 1, 4c, 5a |
| gateware/sv/ | Optional SystemVerilog mailbox + cocotb test | 6 |
| devicetree/ | Device-tree overlay that adds the mailbox node | 4c, 4d |
| driver/hello, driver/membuf | Practice modules for your PC / QEMU | 4a, 4b |
| driver/mailbox/ | The real platform driver: /dev/mailbox + sysfs + IRQ | 4d |
| userspace/mailbox-logger/ | Daemon: /dev/mailbox -> CSV + UDP | 5b |
| userspace/host/ | PC-side receiver (Python) that saves the UDP stream to CSV | 5b |
| stm32/ | User code for a CubeIDE project: frame builder, CRC-8, SPI sender | 3 |
| buildroot-external/ | BR2_EXTERNAL tree: defconfig, rootfs overlay, init script, packages | 2, 4d, 5b |

## Interfaces live in one place

- Frame layout and CRC: `common/mailbox_frame.h` and `docs/ICD.md`
- Register map: `driver/mailbox/mailbox_regs.h` (must match `build/jc_arty/csr.csv`) and `docs/ICD.md`
- Pins: `gateware/jc_pmods.py` and `docs/ICD.md`

Change the ICD first, then these files.

## Where things run

The laptop dual-boots. LiteX, Buildroot, the kernel/driver builds, programming the FPGA and
the serial console all run on the Linux boot (native Ubuntu 24.04). Only Vivado runs on the
Windows boot: `scripts/build_gateware.sh` writes the Vivado project to a folder both boots
can see, `build_bitstream.bat` builds it on Windows, and `scripts/import_bitstream.sh` brings
the bitstream back. Phase 1 walkthrough: `docs/PHASE1.md`. See also `windows/README.md`.
The STM32 project and the PC-side receiver run on the Mac.

## Status of the scaffolds

The kernel modules compile against Linux 6.11 headers, the logger and Phase 0 program compile
with gcc, the overlay compiles with dtc, and the mailbox simulation elaborates and runs in
LiteX. With the TODOs empty they build but do nothing useful; expect "unused" warnings until
you fill them in. Nothing here has run on the real board yet.
