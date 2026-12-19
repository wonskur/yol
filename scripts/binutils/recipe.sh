package_name="binutils"
package_version="2.47"
package_url="https://sourceware.org/pub/binutils/releases/binutils-2.47.tar.xz"

package_dependencies=(
    zlib
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --sysconfdir=/etc
    --enable-ld=default
    --enable-plugins
    --enable-shared
    --disable-werror
    --enable-64-bit-bfd
    --enable-new-dtags
    --with-system-zlib
    --with-lib-path=/usr/lib
    --enable-default-hash-style=gnu
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
