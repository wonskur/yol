package_name="linux"
package_version="6.12.10"
package_url="https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.12.10.tar.xz"

package_dependencies=(
    linux-headers
    kmod
)

package_build_system="custom"

package_build() {
    # New GCC warns about fixed-width identifiers that intentionally omit NUL.
    local warning_flag='$(call cc-option,-Wno-error=unterminated-string-initialization)'
    cd "$SOURCE_DIR"
    make mrproper
    make defconfig
    make -j"$JOBS" KCFLAGS="${KCFLAGS:+$KCFLAGS }$warning_flag"
    make KCFLAGS="${KCFLAGS:+$KCFLAGS }$warning_flag" INSTALL_MOD_PATH="$SYSROOT" modules_install
    mkdir -p "$SYSROOT/boot"
    cp -iv arch/x86/boot/bzImage "$SYSROOT/boot/vmlinuz-$package_version"
    cp -iv System.map "$SYSROOT/boot/System.map-$package_version"
    cp -iv .config "$SYSROOT/boot/config-$package_version"
}
