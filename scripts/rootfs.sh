#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/scripts/env.sh"
source "$SCRIPT_DIR/config/build.conf"

if [ "$(whoami)" != "$BUILDER" ]; then
    echo "You must be $BUILDER to run this script"
    exit 1
fi

echo "Creating rootfs at $ROOTFS"

mkdir -p "$ROOTFS"/{bin,boot,dev,etc,home,lib,lib64,mnt,opt,proc,root,run,sbin,sys,tmp}
mkdir -p "$ROOTFS"/etc/systemd/system/getty.target.wants
mkdir -p "$ROOTFS"/usr/{bin,include,lib,sbin,share}
mkdir -p "$ROOTFS"/var/{log,tmp,run}

chmod 1777 "$ROOTFS/tmp" "$ROOTFS/var/tmp"
chmod 0700 "$ROOTFS/root"

# Copy sysroot into rootfs
cp -a "$SYSROOT"/* "$ROOTFS"/

# Basic symlinks
ln -sf /usr/bin/bash "$ROOTFS/bin/sh"
ln -sf /usr/bin/bash "$ROOTFS/bin/bash"
ln -sf /usr/lib/systemd/systemd "$ROOTFS/sbin/init"
ln -sf /usr/lib/systemd/systemd "$ROOTFS/init"

# /etc/passwd
cat > "$ROOTFS/etc/passwd" << 'EOF'
root:x:0:0:root:/root:/bin/bash
nobody:x:65534:65534:nobody:/:/bin/false
EOF

# /etc/group
cat > "$ROOTFS/etc/group" << 'EOF'
root:x:0:
tty:x:5:
disk:x:6:
wheel:x:10:
nogroup:x:65534:
EOF

# /etc/hostname & /etc/hosts
echo "yol" > "$ROOTFS/etc/hostname"
cat > "$ROOTFS/etc/hosts" << 'EOF'
127.0.0.1 localhost yol
::1       localhost yol
EOF

cat > "$ROOTFS/etc/ld.so.conf" << 'EOF'
/usr/lib
/usr/lib64
EOF

# /etc/fstab
cat > "$ROOTFS/etc/fstab" << 'EOF'
proc   /proc     proc   nosuid,noexec,nodev 0 0
sysfs  /sys      sysfs  nosuid,noexec,nodev 0 0
devtmpfs /dev    devtmpfs mode=0755,nosuid  0 0
tmpfs  /run      tmpfs  defaults            0 0
tmpfs  /tmp      tmpfs  defaults            0 0
EOF

# systemd setup
: > "$ROOTFS/etc/machine-id"
ln -sf /usr/lib/systemd/system/multi-user.target "$ROOTFS/etc/systemd/system/default.target"
ln -sf /usr/lib/systemd/system/getty@.service "$ROOTFS/etc/systemd/system/getty.target.wants/getty@tty1.service"

# /etc/profile
cat > "$ROOTFS/etc/profile" << 'EOF'
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export HOME=/root
export TERM=linux
PS1='\u@\h:\w\$ '
EOF

# /etc/os-release
cat > "$ROOTFS/etc/os-release" << 'EOF'
NAME="YOL"
ID=yol
PRETTY_NAME="Your Own Linux"
EOF

echo "Rootfs ready at $ROOTFS"
