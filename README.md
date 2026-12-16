# Nya OS

Nya OS is a small 64-bit operating system based on **ZealOS**, a modern fork of
**TempleOS**. It is not Linux and not Debian: the kernel, the compiler and every
app are written in ZealC (HolyC).

Nya OS adds what you need to work on top of ZealOS:

| Feature | How to use it |
| --- | --- |
| Desktop with a big top bar (apps, date, clock, network, Lock) | Click an app in the top bar |
| 6 wallpapers, each with its own colour theme for the whole desktop | `wallpaper neko` or top bar > Wallpaper |
| Nya Web, a small text web browser (links, search) | `web example.com`, `web cat videos`, or top bar > Web |
| Notes in Markdown with a preview | `notes Monday` |
| Calculator | `calc` (window) or `calc 12*4+7` (quick math) |
| Calendar: day, week and month views, reminders 15 min before | `calendar`, `calendar add` |
| `tmp`, a simple package manager (official repository only) | `tmp search`, `tmp install budget` |
| Simple terminal commands with examples | `help`, `list`, `open`, `copy`, `move`, `delete`, `mkdir`, `cd` |
| Window snapping | Alt+Left, Alt+Right, Alt+Up (maximize), Alt+Down (center) |
| Window resizing | drag the corner grip or the left edge, or Alt+Shift+arrows |
| Screen lock and start-up password | click Lock: the first time it asks you to choose a password |
| Simple installer: one disk, one question, three steps | answer y at start, or type `install` |
| Easy-to-read font (the thin classic one is still there) | `font`, `font classic`, `font nya` |

New windows open centered. Drag a window by its title: an outline follows the mouse
and the window lands where you let go. Resize it the same way by its corner grip.
ZealC still works in the terminal, so `Dir;` or `1+2*3;` work too.

## Download

Get the ISO from [Releases](https://github.com/knsumed/nya-os/releases/latest).

* **Nya-OS-<date>.iso**: boots on 64-bit PCs, BIOS and UEFI. Copy it to a
  [Ventoy](https://www.ventoy.net) USB stick, or write it to a USB stick or CD.
* Nya-OS-BIOS-<date>.iso: old-style BIOS-only CD image.

Needs a 64-bit CPU and at least 512 MB of RAM. The whole ISO is a few MB.

## Virtual machines

GNOME Boxes: `vm/make-boxes-vm.sh Nya-OS.iso`, then start "Nya OS" in Boxes.
Add `fresh` to start again on an empty disk. On NixOS it gets virsh and qemu-img with nix-shell.
QEMU, VirtualBox and VMware: see [vm/README.md](vm/README.md).

## Nya Web

Nya Web shows the text and links of web pages: no pictures, no videos, no
JavaScript. It speaks plain HTTP. Secure sites (https) are opened through
[FrogFind](http://frogfind.com), a free service that turns modern sites into
simple pages, and searches go through FrogFind too. The network starts the
first time you open Web.

It needs a wired network card Nya OS knows: AMD PCnet (VirtualBox "PCnet-FAST
III", QEMU `pcnet`), Intel E1000 (82545EM) or Realtek RTL8139. The scripts in
`vm/` add a PCnet card.

## Wallpapers and colour themes

The six pictures are in `art/wallpapers`. Nya OS shows 16 colours at a time, so
`build/wallpapers/make-walls.py` makes, for each picture, a 16-colour theme
taken from the picture (windows, bar and accents follow it) and the picture
itself in those colours. Change wallpaper with `wallpaper` and a name:
`sword`, `wave`, `neko`, `elephant`, `sword rose`, `elephant rose`.

## What Nya OS cannot do

Nya OS is a TempleOS-family system, so it has **no Wi-Fi, no Bluetooth and no
USB storage drivers**, and the web browser shows text only. The disk must be
SATA (AHCI) or IDE. ZIP files are not supported yet.

## Build

The ISO is built by GitHub Actions on every push to `main`
(see `.github/workflows/build.yml`). To build it yourself on Linux with KVM:

```sh
cd build
./build-iso.sh
```

The Linux (Debian) version of Nya OS that came before is kept in the
`linux-edition` branch.

## Licence

ZealOS and Nya OS code are public domain, except `zealbooter` (BSD 2-clause).
See `ZEALOS-README.md` and `LICENSE`.
