package_name="shadow"
package_version="4.17.3"
package_url="https://github.com/shadow-maint/shadow/releases/download/4.17.3/shadow-4.17.3.tar.xz"

package_dependencies=(
    glibc
    libxcrypt
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --sysconfdir=/etc
    --disable-static
    --without-libbsd
    --with-group-name-max-length=32
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
