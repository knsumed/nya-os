#!/bin/bash
# Build the Nya OS ISO: 64-bit (amd64), boots in BIOS and UEFI, Ventoy-ready.
#   sudo ./build.sh
# Needs a Linux PC (Debian, Ubuntu, Mint...), root, an internet connection
# and about 15 GB of free disk. Takes 20 to 60 minutes.
# The ISO ends up in out/.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

if [ "$(id -u)" -ne 0 ]; then
	echo "Run as root: sudo ./build.sh"
	exit 1
fi

LB_DEB=live-build_20250505+deb13u1_all.deb
DEBOOTSTRAP_DEB=debootstrap_1.0.141_all.deb
POOL=http://deb.debian.org/debian/pool/main

has_debian_live_build() {
	local v
	v=$(lb --version 2>/dev/null || true)
	[[ "$v" =~ ^202[4-9] ]]
}

if ! has_debian_live_build; then
	echo ">>> Installing the build tools (Debian live-build)"
	apt-get update
	if grep -q '^VERSION_CODENAME=trixie' /etc/os-release 2>/dev/null; then
		apt-get install -y live-build debootstrap
	else
		# Other distributions ship an older or different live-build: use Debian's.
		dl=$(mktemp -d)
		curl -fL -o "$dl/$LB_DEB" "$POOL/l/live-build/$LB_DEB"
		curl -fL -o "$dl/$DEBOOTSTRAP_DEB" "$POOL/d/debootstrap/$DEBOOTSTRAP_DEB"
		apt-get install -y "$dl/$DEBOOTSTRAP_DEB" "$dl/$LB_DEB" debian-archive-keyring
	fi
	apt-get install -y xorriso squashfs-tools mtools dosfstools cpio
fi

echo ">>> Drawing the window theme and top bar"
python3 tools/make-xfwm4-theme.py config/includes.chroot/usr/share/themes/Nya/xfwm4
python3 tools/make-panel.py

echo ">>> Cleaning the previous build"
lb clean --purge >/dev/null 2>&1 || true

echo ">>> Configuring"
lb config

echo ">>> Building (this is the long part; full log in build.log)"
lb build

mkdir -p out
iso=out/nya-os-0.1-amd64.iso
mv -f nya-os-amd64.hybrid.iso "$iso"
(cd out && sha256sum "$(basename "$iso")" > "$(basename "$iso").sha256")

echo
echo ">>> Done: $iso ($(du -h "$iso" | cut -f1))"
echo "    Copy it onto your Ventoy USB stick and boot from the stick."
