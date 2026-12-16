#!/bin/sh
# Make a "Nya OS" virtual machine that shows up in GNOME Boxes.
#   ./make-boxes-vm.sh Nya-OS.iso          (keeps the VM disk)
#   ./make-boxes-vm.sh Nya-OS.iso fresh    (empty disk: install again)
# Works with Boxes from your distribution and with the Flatpak version.
# Nya OS needs its disk and CD on SATA (AHCI), so we define the VM ourselves
# instead of letting Boxes pick virtio, which Nya OS cannot use.
# The network card is an AMD PCnet, which the Nya OS web browser can use.
# The PC speaker (beeper) is on, for the Nya Music player.
set -e
[ -f "$1" ] || { echo "Give the ISO file: $0 Nya-OS.iso"; exit 1; }
ISO="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"

if command -v flatpak > /dev/null && flatpak info org.gnome.Boxes > /dev/null 2>&1 && ! command -v gnome-boxes > /dev/null; then
	RUN="flatpak run --command"
	VIRSH="$RUN=virsh org.gnome.Boxes"
	QIMG="$RUN=qemu-img org.gnome.Boxes"
	IMAGES="$HOME/.var/app/org.gnome.Boxes/data/gnome-boxes/images"
else
	if ! { command -v virsh && command -v qemu-img; } > /dev/null && command -v nix-shell > /dev/null && [ -z "$NYA_IN_NIX" ]; then
		# NixOS: get virsh and qemu-img for this run only
		echo "Getting virsh and qemu-img with nix-shell..."
		SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
		exec env NYA_IN_NIX=1 nix-shell -p libvirt qemu-utils --run "sh '$SELF' '$ISO' '${2:-}'"
	fi
	VIRSH="virsh"
	QIMG="qemu-img"
	IMAGES="$HOME/.local/share/gnome-boxes/images"
fi
mkdir -p "$IMAGES"
DISK="$IMAGES/nya-os.qcow2"
[ "$2" = "fresh" ] && rm -f "$DISK"
[ -f "$DISK" ] || $QIMG create -f qcow2 "$DISK" 4G   # an existing disk is kept

XML="$(mktemp)"
cat > "$XML" <<XEOF
<domain type='kvm'>
  <name>nya-os</name>
  <title>Nya OS</title>
  <memory unit='MiB'>1024</memory>
  <vcpu>2</vcpu>
  <os>
    <type arch='x86_64' machine='q35'>hvm</type>
    <boot dev='hd'/>
    <boot dev='cdrom'/>
  </os>
  <features><acpi/><apic/></features>
  <cpu mode='host-passthrough'/>
  <clock offset='localtime'/>
  <on_reboot>restart</on_reboot>
  <devices>
    <disk type='file' device='disk'>
      <driver name='qemu' type='qcow2'/>
      <source file='$DISK'/>
      <target dev='sda' bus='sata'/>
    </disk>
    <disk type='file' device='cdrom'>
      <driver name='qemu' type='raw'/>
      <source file='$ISO'/>
      <target dev='sdb' bus='sata'/>
      <readonly/>
    </disk>
    <interface type='user'>
      <model type='pcnet'/>
    </interface>
    <input type='keyboard' bus='ps2'/>
    <input type='mouse' bus='ps2'/>
    <sound model='pcspk'/>
    <graphics type='spice' autoport='yes'/>
    <video><model type='vga' vram='16384'/></video>
  </devices>
</domain>
XEOF
# Remove the old "nya-os" machine first (its disk is kept), else define fails
$VIRSH --connect qemu:///session destroy nya-os > /dev/null 2>&1 || true
$VIRSH --connect qemu:///session undefine nya-os --snapshots-metadata --nvram > /dev/null 2>&1 ||
	$VIRSH --connect qemu:///session undefine nya-os > /dev/null 2>&1 || true
$VIRSH --connect qemu:///session define "$XML"
rm -f "$XML"
echo
echo "Done. Open GNOME Boxes: the \"Nya OS\" machine is in the list. Click it to start."
echo "Install: answer Y, then I, then L, then Y to reboot. It then starts from its disk."
echo "Running this script again updates the machine (new ISO, network card) and keeps its disk."
