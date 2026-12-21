package_name="gmp"
package_version="6.3.0"
package_url="https://ftpmirror.gnu.org/gmp/gmp-6.3.0.tar.xz"

package_dependencies=(
    glibc
)

package_build_system="autotools"

package_prepare() {
    # GMP 6.3.0's compiler checks still use C17 function declarations.
    CC+=" -std=gnu17"
}

package_configure_args=(
    --prefix=/usr
    --enable-cxx
    --disable-static
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
