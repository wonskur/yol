package_name="linux-headers"
package_version="6.12.10"
package_url="https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.12.10.tar.xz"

package_dependencies=()

package_build_system="custom"

package_build() {
    cd "$SOURCE_DIR"
    make mrproper
    make headers
    find usr/include -type f ! -name '*.h' -delete
    mkdir -p "$SYSROOT/usr/include"
    cp -rv usr/include/* "$SYSROOT/usr/include"
}
