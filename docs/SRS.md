# basilOS: Software/System Requirements Specification (SRS)

Project: basilOS, custom Linux on the Arty A7-100T with own driver
Version: 0.1  ·  Date: %TODO  ·  Author: JC

## 1. Purpose and scope
%TODO: two or three sentences. What the system does, what it is part of (weather system),
and what is out of scope (e.g. no USB keyboard, no real-time guarantees on the Linux side).

## 2. Definitions
| Term | Meaning |
| --- | --- |
| Frame | One 12-byte SPI message from the STM32 (see ICD) |
| Mailbox | The SoC peripheral that receives frames and raises an interrupt |
| %TODO | |

## 3. Requirements
Write each as one testable sentence with "shall". Give each an ID; the test plan refers to it.

| ID | Requirement | Verified by (test ID) |
| --- | --- | --- |
| SR-01 | The system shall boot Linux on the Arty A7-100T to a login prompt over serial. | T-01 |
| SR-02 | The STM32 shall send one frame every %TODO ms over SPI on Pmod JA. | T-%TODO |
| SR-03 | The mailbox shall reject frames with a bad CRC and count them. | T-%TODO |
| SR-04 | The driver shall expose each valid frame through /dev/mailbox within %TODO ms. | T-%TODO |
| SR-05 | %TODO: sysfs attributes (latest reading, frame count, CRC error count) | |
| SR-06 | %TODO: logger CSV file location, columns, daily rotation | |
| SR-07 | %TODO: network delivery to the PC | |
| SR-08 | %TODO: console on the monitor through Pmod VGA | |
| SR-09 | %TODO: boot from MicroSD and start logging without a PC | |
| SR-10 | %TODO: stress: 100 Hz for 10 min with no unexplained lost frames | |

## 4. Constraints
- Hardware: Arty A7-100T, Nucleo-F767ZI, Pmod VGA (JB+JC), Pmod MicroSD (JD), STM32 link on JA.
- %TODO: anything else (power, cable length, budget).

## 5. Assumptions and open questions
- %TODO
