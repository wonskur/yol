package_name="xz"
package_version="5.6.4"
package_url="https://github.com/tukaani-project/xz/releases/download/v5.6.4/xz-5.6.4.tar.xz"

package_dependencies=(
    glibc
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --disable-static
    --docdir="/usr/share/doc/xz-$package_version"
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
