package_name="coreutils"
package_version="9.6"
package_url="https://ftpmirror.gnu.org/coreutils/coreutils-9.6.tar.xz"

package_dependencies=(
    glibc
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --enable-no-install-program=kill,uptime
)

package_install_args=('run_help2man=$(SHELL) $(srcdir)/man/dummy-man')
package_make_args=(-j"$JOBS" "${package_install_args[@]}")

package_install_target="install"
