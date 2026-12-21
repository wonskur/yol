package_name="dbus"
package_version="1.16.2"
package_url="https://deb.debian.org/debian/pool/main/d/dbus/dbus_1.16.2.orig.tar.xz"

package_dependencies=(
    glibc
    expat
    systemd
)

package_build_system="meson"

package_configure_args=(
    --prefix=/usr
    --buildtype=release
    -Dsystemd=enabled
    -Dsystemd_system_unitdir=/usr/lib/systemd/system
    -Dsystemd_user_unitdir=/usr/lib/systemd/user
    -Duser_session=true
)
