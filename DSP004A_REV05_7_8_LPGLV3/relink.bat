@echo off
setlocal enabledelayedexpansion

set "TOOLCHAIN=%LOCALAPPDATA%\Arduino15\packages\arduino\tools\avr-gcc\7.3.0-atmel3.6.1-arduino7\bin"
set "INC=-Ilgpl-source\cores\arduino -Ilgpl-source\variants\standard -Ilgpl-source\SoftwareSerial\src -Ilgpl-source\Wire\src"
set "DEFS=-mmcu=atmega328p -DF_CPU=16000000L -DARDUINO=10607 -DARDUINO_AVR_UNO -DARDUINO_ARCH_AVR"
set "CFLAGS=-c -g -Os -Wall -Wextra -std=gnu11 -ffunction-sections -fdata-sections -MMD -flto -fno-fat-lto-objects %DEFS% %INC%"
set "CXXFLAGS=-c -g -Os -Wall -Wextra -std=gnu++11 -fpermissive -fno-exceptions -ffunction-sections -fdata-sections -fno-threadsafe-statics -Wno-error=narrowing -MMD -flto %DEFS% %INC%"

if exist build rmdir /s /q build
mkdir build\core

"%TOOLCHAIN%\avr-g++.exe" %CXXFLAGS% "lgpl-source\SoftwareSerial\src\SoftwareSerial.cpp" -o "build\SoftwareSerial.cpp.o" || exit /b 1
"%TOOLCHAIN%\avr-g++.exe" %CXXFLAGS% "lgpl-source\Wire\src\Wire.cpp" -o "build\Wire.cpp.o" || exit /b 1
"%TOOLCHAIN%\avr-gcc.exe" %CFLAGS% "lgpl-source\Wire\src\utility\twi.c" -o "build\twi.c.o" || exit /b 1

for %%F in (lgpl-source\cores\arduino\*.c) do (
  "%TOOLCHAIN%\avr-gcc.exe" %CFLAGS% "%%F" -o "build\core\%%~nxF.o" || exit /b 1
)
for %%F in (lgpl-source\cores\arduino\*.cpp) do (
  "%TOOLCHAIN%\avr-g++.exe" %CXXFLAGS% "%%F" -o "build\core\%%~nxF.o" || exit /b 1
)
for %%F in (lgpl-source\cores\arduino\*.S) do (
  "%TOOLCHAIN%\avr-gcc.exe" -c -g -x assembler-with-cpp -flto -MMD %DEFS% %INC% "%%F" -o "build\core\%%~nxF.o" || exit /b 1
)

for %%F in (build\core\*.o) do (
  "%TOOLCHAIN%\avr-gcc-ar.exe" rcs "build\core.a" "%%F" || exit /b 1
)

"%TOOLCHAIN%\avr-gcc.exe" -Wall -Wextra -Os -g -flto -fuse-linker-plugin -Wl,--gc-sections -mmcu=atmega328p ^
  -o "build\900_DSP004A_REV05_7_8.ino.elf" ^
  "proprietary-objects\900_DSP004A_REV05_7_8.ino.cpp.o" ^
  "proprietary-objects\MC24AA024.cpp.o" ^
  "build\SoftwareSerial.cpp.o" ^
  "build\Wire.cpp.o" ^
  "build\twi.c.o" ^
  "build\core.a" -lm || exit /b 1

"%TOOLCHAIN%\avr-objcopy.exe" -O ihex -j .eeprom --set-section-flags=.eeprom=alloc,load --no-change-warnings --change-section-lma .eeprom=0 ^
  "build\900_DSP004A_REV05_7_8.ino.elf" "build\900_DSP004A_REV05_7_8.ino.eep" || exit /b 1

"%TOOLCHAIN%\avr-objcopy.exe" -O ihex -R .eeprom ^
  "build\900_DSP004A_REV05_7_8.ino.elf" "build\900_DSP004A_REV05_7_8.ino.hex" || exit /b 1

"%TOOLCHAIN%\avr-size.exe" -A "build\900_DSP004A_REV05_7_8.ino.elf"
echo Done. Output is in build\900_DSP004A_REV05_7_8.ino.hex
