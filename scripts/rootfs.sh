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

# Strip debug symbols from the rootfs copy so the initramfs fits in RAM and packs faster.
echo "Rootfs size before stripping:"
du -sh "$ROOTFS"
du -xhd2 "$ROOTFS" | sort -hr | head -n 15
python3 - "$ROOTFS" << 'PY'
import os
import stat
import subprocess
import sys

rootfs = sys.argv[1]
stripped = 0
for dirpath, _, filenames in os.walk(rootfs):
    for name in filenames:
        path = os.path.join(dirpath, name)
        try:
            st = os.lstat(path)
        except OSError:
            continue
        if not stat.S_ISREG(st.st_mode) or (st.st_mode & 0o6000):
            continue
        try:
            with open(path, "rb") as f:
                magic = f.read(8)
        except OSError:
            continue
        if not (magic.startswith(b"\x7fELF") or magic == b"!<arch>\n"):
            continue
        res = subprocess.run(
            ["strip", "--strip-debug", path],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        if res.returncode == 0:
            os.chmod(path, stat.S_IMODE(st.st_mode))
            stripped += 1
print(f"Stripped debug symbols from {stripped} files")
PY
echo "Rootfs size after stripping:"
du -sh "$ROOTFS"

# Build yolpkg after stripping so GNU strip does not touch the Go binary.
if [[ -d "$SCRIPT_DIR/yolpkg" ]]; then
    echo "Building yolpkg"
    (
        cd "$SCRIPT_DIR/yolpkg"
        CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o "$ROOTFS/usr/bin/yol" .
    )
fi

# Merge /bin, /sbin, and /lib into /usr so systemd finds /sbin/agetty, /sbin/modprobe, etc.
for dir in bin sbin lib; do
    if [[ -d "$ROOTFS/$dir" && ! -L "$ROOTFS/$dir" ]]; then
        mkdir -p "$ROOTFS/usr/$dir"
        cp -an "$ROOTFS/$dir/." "$ROOTFS/usr/$dir/"
        rm -rf "$ROOTFS/$dir"
        ln -s "usr/$dir" "$ROOTFS/$dir"
    fi
done

# Basic symlinks (do not overwrite /usr/bin/bash through the merged /bin symlink)
ln -sf bash "$ROOTFS/usr/bin/sh"
ln -sf /usr/lib/systemd/systemd "$ROOTFS/usr/sbin/init"
ln -sf /usr/lib/systemd/systemd "$ROOTFS/init"

# /etc/passwd
cat > "$ROOTFS/etc/passwd" << 'EOF'
root:x:0:0:root:/root:/bin/bash
nobody:x:65534:65534:nobody:/:/bin/false
EOF

# /etc/shadow (default password for root is "root"; non-zero lastchg avoids forced expiry)
cat > "$ROOTFS/etc/shadow" << 'EOF'
root:$6$SNTaTL/jWi/MbQ9D$nwB551Ufy7y5uQcui/56xvB3.uDk2pYyglc.u4L1CnwFucEjs8ycYfHSSBht76uLwmVYk8FTyNtWF9LH8ECjQ.:20000:0:99999:7:::
nobody:!:20000:0:99999:7:::
EOF
chmod 0600 "$ROOTFS/etc/shadow"

# Use SHA512 in login.defs because libxcrypt is built without legacy DES.
if [[ -f "$ROOTFS/etc/login.defs" ]]; then
    sed -i 's/^#ENCRYPT_METHOD DES$/ENCRYPT_METHOD SHA512/' "$ROOTFS/etc/login.defs"
fi

cat > "$ROOTFS/etc/shells" << 'EOF'
/bin/sh
/bin/bash
/usr/bin/bash
EOF

cat > "$ROOTFS/etc/nsswitch.conf" << 'EOF'
passwd: files
group: files
shadow: files
hosts: files dns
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

# Sanity-check essential merged binaries before packing the ISO.
test -f "$ROOTFS/usr/bin/bash" && test ! -L "$ROOTFS/usr/bin/bash"
test -x "$ROOTFS/bin/sh"
test -x "$ROOTFS/sbin/agetty"

echo "Rootfs ready at $ROOTFS"
