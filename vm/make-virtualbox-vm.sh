#!/bin/sh
# Create and start a VirtualBox VM that is set up for Nya OS (Linux or macOS).
#   ./make-virtualbox-vm.sh Nya-OS-<date>.iso
set -e
ISO="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
VM="Nya OS"
DISK="$HOME/VirtualBox VMs/$VM/nya-os.vdi"
[ -f "$ISO" ] || { echo "Give the ISO file: $0 Nya-OS-<date>.iso"; exit 1; }

VBoxManage createvm --name "$VM" --ostype Other_64 --register
VBoxManage modifyvm "$VM" --memory 1024 --cpus 2 --ioapic on \
	--graphicscontroller vboxvga --vram 16 --boot1 dvd --boot2 disk --boot3 none --boot4 none \
	--nic1 nat --nictype1 Am79C973
VBoxManage createmedium disk --filename "$DISK" --size 4096
# Nya OS needs SATA (AHCI), not IDE: the disk and the CD both go on it.
VBoxManage storagectl "$VM" --name SATA --add sata --controller IntelAhci --portcount 2 --hostiocache on
VBoxManage storageattach "$VM" --storagectl SATA --port 0 --device 0 --type hdd --medium "$DISK"
VBoxManage storageattach "$VM" --storagectl SATA --port 1 --device 0 --type dvddrive --medium "$ISO"
VBoxManage startvm "$VM"
