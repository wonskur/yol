package_name="zlib"
package_version="1.3.1"
package_url="https://zlib.net/fossils/zlib-1.3.1.tar.gz"

package_dependencies=(
    glibc
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
