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

# A small local web site for the browser test (the VM sees the host as 10.0.2.2)
mkdir -p "$OUT/www"
cat > "$OUT/www/index.html" <<'HEOF'
<!DOCTYPE html>
<html><head><title>Nya test page</title><style>body{color:red}</style>
<script>document.write("no scripts here");</script></head>
<body><h1>Hello from the host</h1>
<p>This page tests the Nya OS web browser: caf&eacute;, &amp; signs, a $5 price, and UTF-8: déjà vu.</p>
<ul><li>First item</li><li>Second <b>bold</b> item</li></ul>
<p><img src="https://upload.wikimedia.org/wikipedia/commons/a/a9/Example.jpg" alt="example picture"></p>
<p><a href="/page2.html">Go to page two</a> | <a href="http://example.com/">example.com</a></p>
<form action="/search"><input type="text" name="q"><input type="submit" value="Go"></form>
</body></html>
HEOF
printf '<html><head><title>Page two</title></head><body><p>You followed the link. <a href="/">Back home</a></p></body></html>' > "$OUT/www/page2.html"
python3 -m http.server 8088 --bind 127.0.0.1 --directory "$OUT/www" > "$OUT/http.log" 2>&1 &
HPID=$!

qemu-system-x86_64 -machine q35 $KVM -m 1G -rtc base=localtime -smp 2 \
	-cdrom "$ISO" -display none -monitor unix:"$MON",server,nowait \
	-nic user,model=pcnet &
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
			':') k=shift-semicolon ;;
			';') k=semicolon ;;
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
type_text "tmp window"
sleep 6
shot 04b-packages
mon "sendkey esc"; sleep 2
type_text "clear"
sleep 2
type_text "fastfetch"
sleep 8
shot 04c-fastfetch
mon "sendkey meta_l"; sleep 6
shot 04d-launcher-super
mon "sendkey p"; mon "sendkey a"
sleep 2
shot 04e-launcher-search
mon "sendkey esc"; sleep 3
type_text "paint"
sleep 8
shot 04f-paint
mon "sendkey esc"; sleep 3
type_text "music"
sleep 8
mon "sendkey spc"; sleep 3
shot 04g-music
mon "sendkey esc"; sleep 3
type_text "snake"
sleep 8
mon "sendkey up"; sleep 1; mon "sendkey right"; sleep 1
shot 04g2-snake
mon "sendkey esc"; sleep 3
type_text "settings"
sleep 8
shot 04h-settings
mon "sendkey down"; mon "sendkey down"; mon "sendkey down"; mon "sendkey down"; sleep 2
shot 04i-settings-system
mon "sendkey esc"; sleep 3
type_text "cal"
sleep 4
shot 05-calendar
mon "sendkey esc"; sleep 2
type_text "calc"
sleep 4
shot 06-calculator
mon "sendkey esc"; sleep 2
type_text "wallpaper neko"
sleep 3
shot 07-wallpaper-neko
type_text "wallpaper elephant rose"
sleep 3
shot 08-wallpaper-elephant-rose
type_text "wallpaper wave"
sleep 3
shot 09-wallpaper-wave
type_text "wallpaper sakura tree"
sleep 3
shot 09e-wallpaper-sakura-tree
type_text "wallpaper purple"
sleep 3
shot 09f-wallpaper-purple
type_text "wallpaper sakura"
sleep 3
shot 09g-wallpaper-sakura-branch
type_text "wallpaper sword"
sleep 3

# Lock with no password yet: the lock screen asks for one, then unlocks with it
type_text "lock"
sleep 5
shot 09b-lock-new-password
type_text "nya"
sleep 2
shot 09c-locked
type_text "nya"
sleep 3

# Network applet before connecting
type_text "network"
sleep 4
shot 09d-network-app
mon "sendkey esc"; sleep 2

# Web browser: local page, then the real internet
type_text "web 10.0.2.2:8088"
sleep 40
shot 10-web-local
type_text "NyaWebLink(0);"
sleep 8
shot 11-web-link
type_text "web example.com"
sleep 15
shot 12-web-example
type_text "web templeos"
sleep 20
shot 13-web-search
type_text "web https://en.wikipedia.org/wiki/TempleOS"
sleep 30
shot 13b-web-https
sleep 60
shot 13d-web-https-later
# The search box in the top bar
type_text "NyaWebSearchBar;"
sleep 2
shot 13e-web-searchbox
type_text "68k.news"
sleep 25
shot 13f-web-searchbox-go
type_text "network"
sleep 4
shot 13c-network-connected
mon "sendkey esc"; sleep 2

# Move the browser window with the mouse: the outline follows the mouse
mon "mouse_move -2000 -2000"; sleep 0.5
mon "mouse_move -2000 -2000"; sleep 0.5
mon "mouse_move 300 60"; sleep 1
mon "mouse_button 1"; sleep 0.5
mon "mouse_move 40 30"; sleep 1
mon "mouse_move 40 30"; sleep 1
shot 14-window-drag
mon "mouse_button 0"; sleep 2
shot 15-window-dropped
cat "$OUT/http.log" || true
mon "quit" || true
wait $QPID || true
kill $HPID 2>/dev/null || true
rm -rf "$OUT/www" "$OUT/http.log"
