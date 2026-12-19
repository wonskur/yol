package_name="gzip"
package_version="1.13"
package_url="https://ftpmirror.gnu.org/gzip/gzip-1.13.tar.xz"

package_dependencies=(
    glibc
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
