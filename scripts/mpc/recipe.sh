package_name="mpc"
package_version="1.3.1"
package_url="https://ftpmirror.gnu.org/mpc/mpc-1.3.1.tar.gz"

package_dependencies=(
    glibc
    gmp
    mpfr
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --disable-static
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
