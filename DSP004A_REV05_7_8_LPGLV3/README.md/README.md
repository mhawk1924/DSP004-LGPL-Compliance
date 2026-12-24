# DSP004A (Rev 05_7_8) — LGPLv3 Relinking Package

This repository provides the open-source libraries, pre-compiled proprietary object files, and build script required to relink the firmware for the **Pronto Electronic Displays LLC DSP004A (Rev 05_7_8)** sub-assembly in compliance with the GNU Lesser General Public License v3.0 (LGPLv3).

## Repository Contents

* `lgpl-source/` — Source code for the LGPL-licensed Arduino AVR core and libraries (`cores/arduino`, `variants/standard`, `SoftwareSerial`, and `Wire`).
* `proprietary-objects/` — Pre-compiled object files (`900_DSP004A_REV05_7_8.ino.cpp.o` and `MC24AA024.cpp.o`) containing the proprietary application firmware.
* `relink.bat` — Windows batch script that compiles the LGPL source files, links them with the proprietary object files, and generates the final `.hex` and `.eep` firmware binaries.
* `LICENSE-LGPL-3.0.txt` — Full text of the GNU Lesser General Public License v3.0.
* `LICENSE-GPL-3.0.txt` — Full text of the GNU General Public License v3.0 (incorporated by reference in LGPLv3).

## Prerequisites

* **Operating System:** Windows 10 or Windows 11
* **Toolchain:** Arduino AVR GCC Toolchain (`7.3.0-atmel3.6.1-arduino7`), installed automatically when installing **Arduino AVR Boards** via the Arduino IDE.
  * Default path expected by `relink.bat`:
    `%LOCALAPPDATA%\Arduino15\packages\arduino\tools\avr-gcc\7.3.0-atmel3.6.1-arduino7\bin`
  * *Note: The proprietary object files were compiled with Link-Time Optimization (`-flto`) using this exact compiler version. Using a different compiler version or disabling `-flto` may cause linker errors.*

## How to Rebuild the Firmware

1. Clone or download this repository to a local directory (avoid cloud-synced folders such as OneDrive, which can interfere with command-line compiler file access).
2. Open **Command Prompt** (`cmd.exe`) and navigate to the root of this repository.
3. Run the relink script:
   ```cmd
   relink.bat
   ```
4. Once complete, the newly linked firmware files will be located in the `build\` directory:
   * `build\900_DSP004A_REV05_7_8.ino.hex` (Flash image)
   * `build\900_DSP004A_REV05_7_8.ino.eep` (EEPROM image)

## Target Microcontroller & Flashing Notes

* **Target MCU:** Microchip ATmega328P @ 16 MHz (`-mmcu=atmega328p -DF_CPU=16000000L`)
* **Flashing:** The generated `.hex` file can be programmed onto the ATmega328P using `avrdude` and a compatible AVR ISP programmer.
* **Hardware Caution:** Connector **P1** on the DSP004A PCB is an unpopulated, factory-use-only ICSP header with a **non-standard pinout**. Do not connect a standard 6-pin AVR ISP cable directly to P1 without matching the pinout, as doing so may damage your programmer and/or the device.

## License & Copyright

* The Arduino core and libraries in `lgpl-source/` are licensed under the **GNU Lesser General Public License v3.0 (LGPLv3)**. See `LICENSE-LGPL-3.0.txt` and `LICENSE-GPL-3.0.txt` for full terms.
* The compiled object files in `proprietary-objects/` are Copyright © Pronto Electronic Displays LLC. All rights reserved. Redistribution or reverse engineering of the proprietary object files is permitted only to the extent explicitly granted under Section 4 of the LGPLv3 for modifying and relinking the LGPL-licensed components.
