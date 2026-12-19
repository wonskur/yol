package_name="ncurses"
package_version="6.6"
package_url="https://ftp.gnu.org/pub/gnu/ncurses/ncurses-6.6.tar.gz"

package_dependencies=(
    glibc
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --mandir=/usr/share/man
    --with-shared
    --without-debug
    --without-normal
    --with-cxx-shared
    --enable-widec
    --enable-pc-files
    --with-pkg-config-libdir=/usr/lib/pkgconfig
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"