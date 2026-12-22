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

remove_libtool_archives() {
    # Installed .la files point at their final prefix outside the sysroot.
    find "$SYSROOT" -type f -name '*.la' -delete
}

remove_libtool_archives

configure_target_build() {
    # Restrict pkg-config to target packages and prefer staged compiler inputs.
    export PKG_CONFIG_PATH=
    export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"
    export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/lib64/pkgconfig:$SYSROOT/usr/share/pkgconfig:$SYSROOT/lib/pkgconfig:$SYSROOT/lib64/pkgconfig"

    local compiler_flags="--sysroot=$SYSROOT -B$SYSROOT/usr/lib/ -B$SYSROOT/usr/lib64/ -B$SYSROOT/lib/ -B$SYSROOT/lib64/"
    export CC_FOR_BUILD="${CC_FOR_BUILD:-${CC:-gcc}}"
    export CC="${CC:-gcc} $compiler_flags"
    export CXX="${CXX:-g++} $compiler_flags"
    export LDFLAGS="${LDFLAGS:+$LDFLAGS }-Wl,-rpath-link,$SYSROOT/usr/lib:$SYSROOT/usr/lib64:$SYSROOT/lib:$SYSROOT/lib64"
}

build_package() (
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
    unset package_dependencies package_configure_args package_make_args package_install_args
    unset -f package_build package_prepare 2>/dev/null || true

    source "$recipe"

    local dep
    for dep in "${package_dependencies[@]}"; do
        build_package "$dep"
    done

    if [[ "$pkg" == "linux-headers" ]]; then
        SOURCE_DIR="$SOURCES/linux-$package_version"
    else
        SOURCE_DIR="$SOURCES/${package_name}-${package_version}"
    fi

    if [[ ! -d "$SOURCE_DIR" ]]; then
        echo "Source directory not found: $SOURCE_DIR" >&2
        return 1
    fi

    case "$pkg" in
        linux-headers|glibc|linux) ;; # The bootstrap and kernel tools use the host.
        *) configure_target_build ;;
    esac

    if declare -F package_prepare >/dev/null; then
        package_prepare
    fi

    echo "Building $package_name ($package_version)"

    local build_dir="$BUILD/${package_name}-${package_version}"
    rm -rf "$build_dir"
    mkdir -p "$build_dir"

    if [[ "${package_build_system:-}" == "custom" ]]; then
        package_build
    elif [[ "${package_build_system:-}" == "meson" ]]; then
        meson setup "$build_dir" "$SOURCE_DIR" --libdir=lib "${package_configure_args[@]}"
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
        make DESTDIR="$SYSROOT" "${package_install_args[@]}" "${package_install_target:-install}"
    else
        echo "Unknown build system: ${package_build_system:-none}" >&2
        return 1
    fi

    remove_libtool_archives
    touch "$stamp"
    echo "Done: $pkg"
)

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
    zstd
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
