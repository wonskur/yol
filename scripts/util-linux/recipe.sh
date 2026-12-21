package_name="util-linux"
package_version="2.40.4"
package_url="https://cdn.kernel.org/pub/linux/utils/util-linux/v2.40/util-linux-2.40.4.tar.xz"

package_dependencies=(
    glibc
    libxcrypt
    ncurses
    zlib
)

package_build_system="autotools"

package_prepare() {
    # Keep the compound literal intact as an argument to glibc's bsearch macro.
    sed -i 's/{\.fd = fd,}, local\.iov_base/{.fd = fd}, local.iov_base/' \
        "$SOURCE_DIR/misc-utils/lsfd.c"
}

package_configure_args=(
    --prefix=/usr
    --bindir=/usr/bin
    --sbindir=/usr/sbin
    --libdir=/usr/lib
    --runstatedir=/run
    --without-python
    --without-systemd
    --without-udev
    --without-cap-ng
    --without-tinfo
    --without-readline
    --disable-chfn-chsh
    --disable-login
    --disable-nologin
    --disable-su
    --disable-setpriv
    --disable-runuser
    --disable-pylibmount
    --disable-liblastlog2
    --disable-use-tty-group
    --disable-makeinstall-chown
    --disable-static
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
