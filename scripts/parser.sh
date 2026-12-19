#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/scripts/env.sh"
source "$SCRIPT_DIR/config/build.conf"

if [ "$(whoami)" != "$BUILDER" ]; then
    echo "You must be $BUILDER to run this script"
    exit 1
fi

mkdir -p "$BUILD" "$SYSROOT"

build_package() {
    local pkg="$1"
    local recipe="$SCRIPT_DIR/scripts/$pkg/recipe.sh"
    local stamp="$BUILD/.built-$pkg"

    if [[ -f "$stamp" ]]; then
        echo "Already built: $pkg"
        return 0
    fi

    if [[ ! -f "$recipe" ]]; then
        echo "Recipe not found: $recipe" >&2
        return 1
    fi

    # Reset package variables before sourcing
    unset package_name package_version package_url package_build_system package_install_target package_out_of_tree
    unset package_dependencies package_configure_args package_make_args
    unset -f package_build 2>/dev/null || true

    # First pass to get dependencies
    SOURCE_DIR=""
    source "$recipe"

    local deps=("${package_dependencies[@]+"${package_dependencies[@]}"}")
    for dep in "${deps[@]+"${deps[@]}"}"; do
        build_package "$dep"
    done

    # Re-source after recursive calls so variables aren't overwritten
    unset package_name package_version package_url package_build_system package_install_target package_out_of_tree
    unset package_dependencies package_configure_args package_make_args
    unset -f package_build 2>/dev/null || true
    source "$recipe"

    if [[ "$pkg" == "linux-headers" ]]; then
        SOURCE_DIR="$SOURCES/linux-$package_version"
    else
        SOURCE_DIR="$SOURCES/${package_name}-${package_version}"
    fi

    if [[ ! -d "$SOURCE_DIR" ]]; then
        echo "Source directory not found: $SOURCE_DIR" >&2
        return 1
    fi

    # Re-source once more with SOURCE_DIR set (needed by recipes like bash)
    source "$recipe"

    echo "Building $package_name ($package_version)"

    local build_dir="$BUILD/${package_name}-${package_version}"
    rm -rf "$build_dir"
    mkdir -p "$build_dir"

    if [[ "${package_build_system:-}" == "custom" ]]; then
        package_build
    elif [[ "${package_build_system:-}" == "meson" ]]; then
        meson setup "$build_dir" "$SOURCE_DIR" "${package_configure_args[@]}"
        ninja -C "$build_dir" -j"$JOBS"
        DESTDIR="$SYSROOT" ninja -C "$build_dir" install
    elif [[ "${package_build_system:-}" == "autotools" ]]; then
        if [[ "${package_out_of_tree:-false}" == "true" || "$pkg" == "glibc" ]]; then
            cd "$build_dir"
            "$SOURCE_DIR/configure" "${package_configure_args[@]}"
        else
            cd "$SOURCE_DIR"
            ./configure "${package_configure_args[@]}"
        fi
        make "${package_make_args[@]}"
        make DESTDIR="$SYSROOT" "${package_install_target:-install}"
    else
        echo "Unknown build system: ${package_build_system:-none}" >&2
        return 1
    fi

    touch "$stamp"
    echo "Done: $pkg"
}

base_packages=(
    linux-headers
    glibc
    zlib
    gmp
    mpfr
    mpc
    binutils
    gcc
    ncurses
    bash
    coreutils
    util-linux
    procps-ng
    findutils
    grep
    sed
    gawk
    tar
    gzip
    xz
    kmod
    e2fsprogs
    shadow
    libcap
    libxcrypt
    expat
    systemd
    dbus
    iproute2
    linux
)

if [[ $# -gt 0 && "$1" != "all" ]]; then
    for pkg in "$@"; do
        build_package "$pkg"
    done
else
    for pkg in "${base_packages[@]}"; do
        build_package "$pkg"
    done
fi
