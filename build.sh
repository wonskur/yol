#!/usr/bin/env bash
set -e

source ./scripts/env.sh
source ./config/build.conf

# Create user if not exists
if ! id "$BUILDER" &>/dev/null; then
    useradd -m -s /bin/bash "$BUILDER"
fi

# Create directories
mkdir -p "$DISTRO" "$SOURCES" "$BUILD" "$TOOLS" "$SYSROOT" "$ROOTFS"

# Set permissions
chown -R "$BUILDER":"$BUILDER" "$DISTRO"

echo "Environment ready. Switch to $BUILDER and run ./scripts/download.sh -> ./scripts/extract.sh -> ./scripts/parser.sh"
