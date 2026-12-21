package_name="kmod"
package_version="34"
package_url="https://cdn.kernel.org/pub/linux/utils/kernel/kmod/kmod-34.tar.xz"

package_dependencies=(
    glibc
    zlib
    xz
)

package_build_system="meson"

package_configure_args=(
    --prefix=/usr
    --sysconfdir=/etc
    -Dxz=enabled
    -Dzlib=enabled
    -Dzstd=disabled
    -Dopenssl=disabled
)
