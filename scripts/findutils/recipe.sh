package_name="findutils"
package_version="4.10.0"
package_url="https://ftpmirror.gnu.org/findutils/findutils-4.10.0.tar.xz"

package_dependencies=(
    glibc
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --localstatedir=/var/lib/locate
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
