package_name="expat"
package_version="2.6.4"
package_url="https://github.com/libexpat/libexpat/releases/download/R_2_6_4/expat-2.6.4.tar.xz"

package_dependencies=(
    glibc
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --disable-static
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
