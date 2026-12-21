package_name="gcc"
package_version="14.4.0"
package_url="https://gcc.gnu.org/pub/gcc/releases/gcc-14.4.0/gcc-14.4.0.tar.xz"

package_dependencies=(
    glibc
    zlib
    gmp
    mpfr
    mpc
    binutils
)

package_build_system="autotools"
package_out_of_tree="true"

package_prepare() {
    # GCC 14's bundled libcody expects UTF-8 literals to have type char.
    CXX+=" -std=gnu++17"
}

package_configure_args=(
    --prefix=/usr
    --enable-languages=c,c++
    --disable-multilib
    --disable-bootstrap
    --with-system-zlib
    --with-sysroot=/
    --with-build-sysroot="$SYSROOT"
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
