package_name="libxcrypt"
package_version="4.4.38"
package_url="https://github.com/besser82/libxcrypt/releases/download/v4.4.38/libxcrypt-4.4.38.tar.xz"

package_dependencies=(
    glibc
)

package_build_system="autotools"

package_prepare() {
    # Keep the writable output buffer mutable with glibc's typed strchr.
    sed -i 's/strchr ((const char \*) intbuf->retval/strchr ((char *) intbuf->retval/' \
        "$SOURCE_DIR/lib/crypt-gost-yescrypt.c"
}

package_configure_args=(
    --prefix=/usr
    --enable-hashes=strong,glibc
    --enable-obsolete-api=no
    --disable-static
)

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
