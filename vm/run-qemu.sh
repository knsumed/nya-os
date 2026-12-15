#!/bin/sh
# Run Nya OS in QEMU (Linux or macOS).
#   ./run-qemu.sh Nya-OS-<date>.iso    first time: boot the ISO, then install
#   ./run-qemu.sh                      after install: boot from the virtual disk
# The virtual disk is nya-disk.qcow2 next to this script.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
DISK="$DIR/nya-disk.qcow2"
[ -f "$DISK" ] || qemu-img create -f qcow2 "$DISK" 4G

# Use hardware acceleration when there is one, else plain emulation.
ACCEL="-accel tcg"
case "$(uname)" in
	Linux)  [ -w /dev/kvm ] && ACCEL="-accel kvm" ;;
	Darwin) ACCEL="-accel hvf" ;;
esac

CD=""
if [ -n "$1" ]; then
	CD="-cdrom $1 -boot once=d"
fi

# q35 = SATA (AHCI) disk and CD, which Nya OS needs.
exec qemu-system-x86_64 -machine q35 $ACCEL -cpu max -smp 2 -m 1G \
	-rtc base=localtime -drive file="$DISK",format=qcow2 $CD \
	-nic user,model=pcnet
