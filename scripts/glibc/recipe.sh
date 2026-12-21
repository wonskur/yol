package_name="glibc"
package_version="2.44"
package_url="https://ftpmirror.gnu.org/glibc/glibc-2.44.tar.xz"

package_dependencies=(
    linux-headers
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --libdir=/usr/lib
    --disable-werror
    --enable-kernel=4.19
    --with-headers="$SYSROOT/usr/include"
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
