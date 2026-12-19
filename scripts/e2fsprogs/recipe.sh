package_name="e2fsprogs"
package_version="1.47.2"
package_url="https://downloads.sourceforge.net/project/e2fsprogs/e2fsprogs/v1.47.2/e2fsprogs-1.47.2.tar.gz"

package_dependencies=(
    glibc
    util-linux
)

package_build_system="autotools"
package_out_of_tree="true"

package_configure_args=(
    --prefix=/usr
    --sysconfdir=/etc
    --enable-elf-shlibs
    --disable-libblkid
    --disable-libuuid
    --disable-uuidd
    --disable-fsck
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
