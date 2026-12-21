#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/scripts/env.sh"
source "$SCRIPT_DIR/config/build.conf"

if [ "$(whoami)" != "$BUILDER" ]; then
    echo "You must be $BUILDER to run this script"
    exit 1
fi

ISO_DIR="$BUILD/iso"
ISO_OUT="$DISTRO/yol.iso"
INITRAMFS="$BUILD/initramfs.cpio.gz"

KERNEL="$(ls "$ROOTFS"/boot/vmlinuz-* 2>/dev/null | head -n 1 || true)"
if [[ -z "$KERNEL" ]]; then
    echo "Kernel not found in $ROOTFS/boot" >&2
    exit 1
fi

# Kernel expects /init when booting from initramfs
if [[ ! -e "$ROOTFS/init" ]]; then
    ln -sf /sbin/init "$ROOTFS/init"
fi

echo "Packing initramfs"
(
    cd "$ROOTFS"
    find . -print0 | cpio --null -o --format=newc --owner=0:0 | gzip -9 > "$INITRAMFS"
)

echo "Preparing ISO layout"
rm -rf "$ISO_DIR"
mkdir -p "$ISO_DIR/boot/grub"

cp "$KERNEL" "$ISO_DIR/boot/vmlinuz"
cp "$INITRAMFS" "$ISO_DIR/boot/initramfs.cpio.gz"

cat > "$ISO_DIR/boot/grub/grub.cfg" << 'EOF'
set timeout=3
set default=0

menuentry "YOL Linux" {
    linux /boot/vmlinuz console=tty0 console=ttyS0,115200 systemd.show_status=1
    initrd /boot/initramfs.cpio.gz
}
EOF

echo "Building $ISO_OUT"
grub-mkrescue -o "$ISO_OUT" "$ISO_DIR"

echo "Done: $ISO_OUT"
