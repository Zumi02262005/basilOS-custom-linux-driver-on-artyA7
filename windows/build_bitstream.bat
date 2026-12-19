@echo off
rem build_bitstream.bat - Windows half of a bitstream build (scripts/build_gateware.sh is the Linux half).
rem
rem export_gateware.sh copies this file into the handoff folder next to @BOARD@.tcl.
rem Double-click it there, or run it from a terminal to watch progress. 10 to 25 minutes.
rem When it ends: reboot into Linux and run scripts/import_bitstream.sh.

setlocal
rem %TODO(P1): the real path of vivado.bat on your laptop. Typical installs:
rem   C:\AMDDesignTools\2025.2\Vivado\bin\vivado.bat   or   C:\Xilinx\Vivado\2024.2\bin\vivado.bat
set "VIVADO=C:\AMDDesignTools\%%TODO_VERSION\Vivado\bin\vivado.bat"
set "BOARD=@BOARD@"

rem Fall back to vivado.bat on PATH if the path above is wrong.
if not exist "%VIVADO%" (
    for /f "delims=" %%v in ('where vivado.bat 2^>nul') do set "VIVADO=%%v"
)
if not exist "%VIVADO%" (
    echo Vivado not found. Set VIVADO in windows\build_bitstream.bat in your repo and re-export.
    pause
    exit /b 1
)

rem Run from the folder this .bat is in, so the relative paths in the .tcl work.
cd /d "%~dp0"
if exist "%BOARD%.bit" del "%BOARD%.bit"
echo Building %BOARD% with %VIVADO% in %CD%
echo Log: %CD%\vivado_windows.log
call "%VIVADO%" -mode batch -source %BOARD%.tcl -log vivado_windows.log -nojournal
if errorlevel 1 (
    echo.
    echo Vivado FAILED. Search vivado_windows.log for the first "ERROR:" line.
    pause
    exit /b 1
)
echo.
echo Done: %CD%\%BOARD%.bit
echo Reboot into Linux and run: scripts/import_bitstream.sh
pause
