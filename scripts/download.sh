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

download() {
    local name="$1"
    local url="$2"
    local dest="$SOURCES/${url##*/}"
    echo "Downloading $name"
    if [[ -f "$dest" ]]; then
        if verify_archive "$dest"; then
            echo "Already exists: $name"
            return 0
        fi
        echo "Removing corrupt archive: $dest" >&2
        rm -f "$dest"
    fi
    wget --tries=5 --timeout=30 --retry-connrefused --retry-on-host-error --retry-on-http-error=429,500,502,503,504 -P "$SOURCES" "$url"
    if ! verify_archive "$dest"; then
        echo "Downloaded file for $name is not a valid archive ($url)" >&2
        rm -f "$dest"
        return 1
    fi
}

for name in "${!packages[@]}"; do
    url="${packages[$name]}"
    download "$name" "$url"
done
