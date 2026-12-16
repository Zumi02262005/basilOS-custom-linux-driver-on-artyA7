# STM32 sender (Phase 3), Nucleo-F767ZI, STM32CubeIDE on the Mac

These are user-code files to drop into a CubeIDE project. CubeMX generates the rest
(HAL, startup, clock tree), so it is not committed here.

## Make the project
1. STM32CubeIDE > New STM32 Project > Board Selector > NUCLEO-F767ZI. Answer "No" to
   "initialise all peripherals in default mode" (keeps Ethernet/USB off the pins you need).
2. In the .ioc pinout:
   - SPI1: Full-Duplex Master, 8 bits, MSB first, CPOL Low, CPHA 1 Edge (mode 0),
     prescaler for about 1 MHz to start. NSS: Disable (CS is a GPIO).
   - %TODO(P3): pick the SPI pins and CS GPIO from UM1974's Zio/morpho tables and write
     them in docs/ICD.md. Check UM1974's solder-bridge notes: on Nucleo-144 boards PA7
     is shared with Ethernet RMII, so either use PB5 for MOSI or confirm the bridge setting.
   - One GPIO output for CS_n, initial level High, label it MBX_CS.
   - TIM6 (or any basic timer) with update interrupt at your frame rate (10 Hz to start).
3. Generate code. Copy `Core/Src/app_sender.c` and `Core/Inc/app_sender.h` into the
   project, and add `common/` (for mailbox_frame.h) to Project > Properties >
   C/C++ Build > Settings > MCU GCC Compiler > Include paths.
4. In `main.c`, inside the USER CODE blocks only:
   - `#include "app_sender.h"` (USER CODE Includes)
   - `app_sender_init(&hspi1);` before the while loop (USER CODE 2)
   - `app_sender_poll();` inside the while loop (USER CODE 3)
   - `HAL_TIM_Base_Start_IT(&htim6);` (USER CODE 2)
   - in `HAL_TIM_PeriodElapsedCallback` (USER CODE 4): `if (htim == &htim6) app_sender_tick();`

Keep wiring short, connect GND between the boards first, and never tie the two 3.3 V rails.
