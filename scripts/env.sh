#!/usr/bin/env bash

export BUILDER="builder"
export HOME="/home/$BUILDER"
export DISTRO="$HOME/distro"
export SOURCES="$DISTRO/sources"
export BUILD="$DISTRO/build"
export TOOLS="$DISTRO/tools"
export SYSROOT="$DISTRO/sysroot"
export ROOTFS="$DISTRO/rootfs"
export JOBS="$(nproc)"
export TARGET="x86_64-unknown-linux-gnu"
export PATH="$TOOLS/bin:$PATH"
