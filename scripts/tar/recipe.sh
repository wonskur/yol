package_name="tar"
package_version="1.35"
package_url="https://ftpmirror.gnu.org/tar/tar-1.35.tar.xz"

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
