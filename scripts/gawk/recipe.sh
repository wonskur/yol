package_name="gawk"
package_version="5.3.1"
package_url="https://ftpmirror.gnu.org/gawk/gawk-5.3.1.tar.xz"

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
