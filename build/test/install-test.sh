#!/bin/sh
# Install Nya OS from the ISO onto an empty virtual SATA disk, then boot the disk.
# Usage: install-test.sh <iso> <out-dir>
set -e
ISO="$1"
OUT="$2"
mkdir -p "$OUT"
MON="$OUT/mon2.sock"
DISK="$OUT/disk.qcow2"
KVM=''
[ -w /dev/kvm ] && KVM='-accel kvm'
qemu-img create -f qcow2 "$DISK" 2G

mon() { echo "$1" | socat - UNIX-CONNECT:"$MON" > /dev/null; }
shot() { mon "screendump $OUT/$1.ppm"; sleep 1; convert "$OUT/$1.ppm" "$OUT/$1.png"; rm -f "$OUT/$1.ppm"; echo "shot $1"; }
key() { mon "sendkey $1"; sleep "$2"; }

qemu-system-x86_64 -machine q35 $KVM -m 1G -rtc base=localtime -smp 2 \
	-drive file="$DISK",format=qcow2 -cdrom "$ISO" -boot once=d \
	-display none -monitor unix:"$MON",server,nowait &
QPID=$!

sleep 45
key y 20          # Install onto the hard drive? yes
shot 10-install-start
key i 90          # new Installation
shot 11-install-copy
for n in 1 2 3 4 5 6; do key l 10; done   # Limine boot loader (BIOS)
shot 12-install-done
for n in 1 2 3; do key y 8; done          # Reboot now
sleep 50
shot 13-installed-desktop
mon "quit" || true
wait $QPID || true
