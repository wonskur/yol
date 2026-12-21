package_name="ncurses"
package_version="6.6"
package_url="https://ftp.gnu.org/pub/gnu/ncurses/ncurses-6.6.tar.gz"

package_dependencies=(
    glibc
)

package_build_system="autotools"

package_prepare() {
    # Keep run_tic from replacing the explicit loader command with a native run.
    local library_path="$SOURCE_DIR/lib:$SYSROOT/lib64:$SYSROOT/usr/lib:$SYSROOT/usr/lib64"
    package_install_args=(
        cross_compiling=yes
        "tic_path=$SYSROOT/lib64/ld-linux-x86-64.so.2 --inhibit-cache --library-path $library_path $SOURCE_DIR/progs/tic"
    )
}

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
