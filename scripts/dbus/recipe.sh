package_name="dbus"
package_version="1.16.2"
package_url="https://dbus.freedesktop.org/releases/dbus/dbus-1.16.2.tar.xz"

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
    -Duser_session=true
)
