@echo off
rem Run Nya OS in QEMU on Windows (install QEMU from qemu.org first).
rem   run-qemu.bat Nya-OS-date.iso    first time: boot the ISO, then install
rem   run-qemu.bat                    after install: boot from the virtual disk
setlocal
set QEMU=qemu-system-x86_64.exe
where %QEMU% >nul 2>nul || set QEMU="%ProgramFiles%\qemu\qemu-system-x86_64.exe"
set QIMG=qemu-img.exe
where %QIMG% >nul 2>nul || set QIMG="%ProgramFiles%\qemu\qemu-img.exe"
set DISK=%~dp0nya-disk.qcow2
if not exist "%DISK%" %QIMG% create -f qcow2 "%DISK%" 4G
set CD=
if not "%~1"=="" set CD=-cdrom "%~1" -boot once=d
rem whpx is Windows' own accelerator, tcg works everywhere
%QEMU% -machine q35 -accel whpx,kernel-irqchip=off -accel tcg -smp 2 -m 1G -rtc base=localtime -drive file="%DISK%",format=qcow2 -nic user,model=pcnet %CD%
