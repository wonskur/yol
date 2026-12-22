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
    # Avoid Meson falling back to CMake and picking up host libssl-dev (-I/usr/include).
    -Dopenssl=disabled
)
