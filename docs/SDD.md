# basilOS: Software/System Design Description (SDD)

Version: 0.1 · Date: %TODO

One section per block. For each: purpose, block diagram (Figure x.y.z), inputs/outputs
(link to the ICD), internal design (state machine, data structures), error handling,
and how it is tested.

## 1. System overview
%TODO: Figure 1.1.a, whole-system block diagram (STM32 -> mailbox -> driver -> logger -> PC).

## 2. SoC (LiteX target `gateware/jc_arty_target.py`)
%TODO: CPU variant, clocks (sys 100 MHz, vga 40 MHz), what is added on top of the reference Arty SoC.

## 3. Mailbox peripheral (`gateware/mailbox.py`)
%TODO: state machine (idle / receiving / check / latch), CDC approach (SPISlave oversamples
in sys clock), how a frame becomes data0..2, CRC check, event and IRQ.

## 4. Kernel driver (`driver/mailbox/mailbox.c`)
%TODO: probe sequence, struct mailbox_dev fields, IRQ handler (top half only or threaded?),
locking (which lock protects what), read()/poll() design, sysfs attributes, remove.

## 5. Logger (`userspace/mailbox-logger/`)
%TODO: main loop, file rotation, UDP sender, signal handling, what happens on errors.

## 6. STM32 firmware (`stm32/`)
%TODO: timer-driven sampling, frame build, SPI transmit, CS timing.

## 7. Buildroot image (`buildroot-external/`)
%TODO: packages added, overlay contents, init order.
