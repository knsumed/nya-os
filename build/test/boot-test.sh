#!/bin/sh
# Boot a Nya OS ISO in QEMU, type a few commands and save screenshots.
# Usage: boot-test.sh <iso> <out-dir>
set -e
ISO="$1"
OUT="$2"
mkdir -p "$OUT"
MON="$OUT/mon.sock"
KVM=''
[ -w /dev/kvm ] && KVM='-accel kvm'

qemu-system-x86_64 -machine q35 $KVM -m 1G -rtc base=localtime -smp 2 \
	-cdrom "$ISO" -display none -monitor unix:"$MON",server,nowait &
QPID=$!

mon() { echo "$1" | socat - UNIX-CONNECT:"$MON" > /dev/null; }
shot() { mon "screendump $OUT/$1.ppm"; sleep 1; convert "$OUT/$1.ppm" "$OUT/$1.png"; rm -f "$OUT/$1.ppm"; echo "shot $1"; }
type_text() {
	# Send each character with QEMU sendkey.
	echo "$1" | fold -w1 | while IFS= read -r c; do
		case "$c" in
			' ') k=spc ;;
			'*') k=shift-8 ;;
			'+') k=shift-equal ;;
			'(') k=shift-9 ;;
			')') k=shift-0 ;;
			'.') k=dot ;;
			'-') k=minus ;;
			'/') k=slash ;;
			[A-Z]) k="shift-$(echo "$c" | tr A-Z a-z)" ;;
			*) k="$c" ;;
		esac
		mon "sendkey $k"
		sleep 0.15
	done
	mon "sendkey ret"
	sleep 2
}

sleep 45
shot 01-boot
mon "sendkey n"; sleep 3
shot 02-live-desktop
type_text "help"
shot 03-help
type_text "calc 12*4+7"
type_text "tmp search"
shot 04-commands
type_text "cal"
sleep 4
shot 05-calendar
mon "sendkey esc"; sleep 2
type_text "calc"
sleep 4
shot 06-calculator
mon "sendkey esc"; sleep 2
type_text "wallpaper sword"
sleep 2
shot 07-wallpaper-sword
mon "quit" || true
wait $QPID || true
