@echo off
rem Create and start a VirtualBox VM that is set up for Nya OS (Windows).
rem   make-virtualbox-vm.bat Nya-OS-date.iso
setlocal
if "%~1"=="" (echo Give the ISO file: make-virtualbox-vm.bat Nya-OS-date.iso & exit /b 1)
set VBOX="%ProgramFiles%\Oracle\VirtualBox\VBoxManage.exe"
set VM=Nya OS
set ISO=%~f1
set DISK=%USERPROFILE%\VirtualBox VMs\%VM%\nya-os.vdi
%VBOX% createvm --name "%VM%" --ostype Other_64 --register
%VBOX% modifyvm "%VM%" --memory 1024 --cpus 2 --ioapic on --graphicscontroller vboxvga --vram 16 --boot1 dvd --boot2 disk --boot3 none --boot4 none --nic1 nat --nictype1 Am79C973
%VBOX% createmedium disk --filename "%DISK%" --size 4096
rem Nya OS needs SATA (AHCI), not IDE: the disk and the CD both go on it.
%VBOX% storagectl "%VM%" --name SATA --add sata --controller IntelAhci --portcount 2 --hostiocache on
%VBOX% storageattach "%VM%" --storagectl SATA --port 0 --device 0 --type hdd --medium "%DISK%"
%VBOX% storageattach "%VM%" --storagectl SATA --port 1 --device 0 --type dvddrive --medium "%ISO%"
%VBOX% startvm "%VM%"
