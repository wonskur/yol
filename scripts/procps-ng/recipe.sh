package_name="procps-ng"
package_version="4.0.5"
package_url="https://sourceforge.net/projects/procps-ng/files/Production/procps-ng-4.0.5.tar.xz"

package_dependencies=(
    glibc
    ncurses
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --disable-static
    --disable-kill
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
