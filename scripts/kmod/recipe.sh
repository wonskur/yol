package_name="kmod"
package_version="34"
package_url="https://cdn.kernel.org/pub/linux/utils/kernel/kmod/kmod-34.tar.xz"

package_dependencies=(
    glibc
    zlib
    xz
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --sysconfdir=/etc
    --with-xz
    --with-zlib
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
