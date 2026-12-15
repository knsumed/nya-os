# Run Nya OS in a virtual machine

Nya OS needs a **64-bit** VM with its disk and CD on a **SATA (AHCI)**
controller. IDE does not work. 1 GB of RAM is plenty.

## QEMU (easiest)

Linux or macOS:

```sh
./run-qemu.sh Nya-OS-<date>.iso     # first time: try or install
./run-qemu.sh                       # after install: start from the disk
```

Windows: install QEMU from qemu.org, then `run-qemu.bat Nya-OS-<date>.iso`.

## VirtualBox

Run `make-virtualbox-vm.sh Nya-OS-<date>.iso` (or the `.bat` on Windows).
It makes a VM called "Nya OS" with the right settings and starts it.

By hand: New VM, type **Other**, version **Other/Unknown (64-bit)**, 1024 MB,
a 4 GB disk. Then Settings > Storage: add a **SATA (AHCI)** controller, move the
disk and the CD drive onto it, remove the IDE controller, put the ISO in the CD drive.

## VMware

New VM from the ISO, guest **Other 64-bit**, 1 GB RAM. Before the first start,
change the CD drive and the disk from IDE to **SATA** (Advanced...).

## Install in the VM

1. Answer **Y** to "Install Nya OS onto the hard drive".
2. Answer **I** (new installation). The VM disk is prepared by itself.
3. If asked Z or L for the boot loader, answer **L**.
4. Answer **Y** to "Reboot Now". The VM then starts from its disk.
   (In VirtualBox, remove the ISO from the CD drive if it starts the CD again.)
