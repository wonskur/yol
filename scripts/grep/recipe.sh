package_name="grep"
package_version="3.11"
package_url="https://ftpmirror.gnu.org/grep/grep-3.11.tar.xz"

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
