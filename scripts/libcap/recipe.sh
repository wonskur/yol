package_name="libcap"
package_version="2.73"
package_url="https://cdn.kernel.org/pub/linux/libs/security/linux-privs/libcap2/libcap-2.73.tar.xz"

package_dependencies=(
    glibc
)

package_build_system="custom"

package_build() {
    cd "$SOURCE_DIR"
    make -j"$JOBS" CC="$CC" prefix=/usr lib=lib
    make CC="$CC" prefix=/usr lib=lib DESTDIR="$SYSROOT" install
}
