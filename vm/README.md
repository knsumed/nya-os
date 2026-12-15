# Run Nya OS in a virtual machine

Nya OS needs a **64-bit** VM with its disk and CD on a **SATA (AHCI)**
controller. IDE does not work. 1 GB of RAM is plenty.
For the web browser, give it an **AMD PCnet** network card (the scripts do).

## GNOME Boxes

Run this in a terminal, with the ISO you downloaded:

```sh
./make-boxes-vm.sh ~/Downloads/Nya-OS-<date>.iso
```

Then open **Boxes** and start **Nya OS**. The script works with Boxes from
Flatpak or from your distribution. It makes a 4 GB disk and a VM with 1 GB of
RAM, its disk and CD on SATA, and a PCnet network card. After the install the VM
starts from its disk. Run the script again with a new ISO to update the machine:
its disk is kept.

Why a script? Boxes puts new disks on **virtio**, which Nya OS cannot read.
By hand: make the VM from the ISO in Boxes, then open its Preferences >
**Edit configuration** and change every `bus='virtio'` (disk) and
`bus='ide'` (CD) to `bus='sata'`.

## QEMU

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
Network: Adapter 1, NAT, Advanced > Adapter Type: **PCnet-FAST III**.

## VMware

New VM from the ISO, guest **Other 64-bit**, 1 GB RAM. Before the first start,
change the CD drive and the disk from IDE to **SATA** (Advanced...).
For the network, add `ethernet0.virtualDev = "vlance"` to the .vmx file (PCnet).

## Install in the VM

1. Answer **Y** to "Install Nya OS onto the hard drive".
2. Answer **I** (new installation). The VM disk is prepared by itself.
3. If asked Z or L for the boot loader, answer **L**.
4. Answer **Y** to "Reboot Now". The VM then starts from its disk.
   (In VirtualBox, remove the ISO from the CD drive if it starts the CD again.)
