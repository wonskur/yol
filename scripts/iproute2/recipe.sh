package_name="iproute2"
package_version="6.13.0"
package_url="https://cdn.kernel.org/pub/linux/utils/net/iproute2/iproute2-6.13.0.tar.xz"

package_dependencies=(
    glibc
)

package_build_system="custom"

package_build() {
    cd "$SOURCE_DIR"
    make -j"$JOBS" CC="$CC" NETNS_RUN_DIR=/run/netns
    make CC="$CC" DESTDIR="$SYSROOT" SBINDIR=/usr/sbin install
}
