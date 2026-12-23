#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
: "${DISTRO:=$HOME/distro}"
SOURCES="${SOURCES:-$DISTRO/sources}"

source "$SCRIPT_DIR/config/packages.sh"

verify_archive() {
    local file="$1"
    case "$file" in
        *.tar.gz|*.tgz)   gzip -t "$file" 2>/dev/null ;;
        *.tar.xz|*.txz)   xz -t "$file" 2>/dev/null ;;
        *.tar.bz2|*.tbz2) bzip2 -t "$file" 2>/dev/null ;;
        *) return 0 ;;
    esac
}

download_candidates() {
    local url="$1"
    # Prefer mirrors.kernel.org because ftpmirror.gnu.org can redirect to a slow/unreachable ftp.gnu.org.
    case "$url" in
        https://ftpmirror.gnu.org/*)
            printf 'https://mirrors.kernel.org/gnu/%s\n' "${url#https://ftpmirror.gnu.org/}"
            ;;
        https://ftp.gnu.org/pub/gnu/*)
            printf 'https://mirrors.kernel.org/gnu/%s\n' "${url#https://ftp.gnu.org/pub/gnu/}"
            ;;
        https://ftp.gnu.org/gnu/*)
            printf 'https://mirrors.kernel.org/gnu/%s\n' "${url#https://ftp.gnu.org/gnu/}"
            ;;
        https://zlib.net/fossils/zlib-*.tar.gz)
            local fname="${url##*/}"
            local ver="${fname#zlib-}"
            ver="${ver%.tar.gz}"
            printf 'https://github.com/madler/zlib/releases/download/v%s/%s\n' "$ver" "$fname"
            ;;
    esac
    printf '%s\n' "$url"
}

download() {
    local name="$1"
    local url="$2"
    local dest="$SOURCES/${url##*/}"
    local candidate
    mkdir -p "$SOURCES"
    echo "Downloading $name"
    if [[ -f "$dest" ]]; then
        if verify_archive "$dest"; then
            echo "Already exists: $name"
            return 0
        fi
        echo "Removing corrupt archive: $dest" >&2
        rm -f "$dest"
    fi
    while IFS= read -r candidate; do
        if wget --tries=3 --timeout=15 --retry-connrefused --retry-on-host-error --retry-on-http-error=429,500,502,503,504 -O "$dest" "$candidate"; then
            if verify_archive "$dest"; then
                return 0
            fi
            echo "Downloaded file for $name is not a valid archive ($candidate)" >&2
        else
            echo "Failed to download $name from $candidate" >&2
        fi
        rm -f "$dest"
    done < <(download_candidates "$url")
    return 1
}

for name in "${!packages[@]}"; do
    url="${packages[$name]}"
    download "$name" "$url"
done
