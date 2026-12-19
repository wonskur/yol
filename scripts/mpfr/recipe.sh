package_name="mpfr"
package_version="4.2.1"
package_url="https://ftpmirror.gnu.org/mpfr/mpfr-4.2.1.tar.xz"

package_dependencies=(
    glibc
    gmp
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --disable-static
    --enable-thread-safe
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
