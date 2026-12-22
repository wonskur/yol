package_name="systemd"
package_version="257.3"
package_url="https://github.com/systemd/systemd/archive/v257.3/systemd-257.3.tar.gz"

package_dependencies=(
    glibc
    libcap
    libxcrypt
    util-linux
    kmod
    xz
    zlib
)

package_build_system="meson"

package_prepare() {
    # Skip running target systemd binaries on the host when interface export is disabled.
    sed -i "s/command : \[export_dbus_interfaces_py/build_by_default : dbus_interfaces_dir != 'no',\n                &/" \
        "$SOURCE_DIR/meson.build"
}

package_configure_args=(
    --prefix=/usr
    --buildtype=release
    -Ddefault-dnssec=no
    -Dfirstboot=false
    -Dinstall-tests=false
    -Dldconfig=true
    -Dsysusers=true
    -Drpmmacrosdir=no
    -Dhomed=disabled
    -Duserdb=false
    -Dman=disabled
    -Dmode=release
    -Dpam=disabled
    -Ddbus-interfaces-dir=no
    # Avoid Meson falling back to CMake and picking up host libssl-dev (-I/usr/include).
    -Dopenssl=disabled
)
