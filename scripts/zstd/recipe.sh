package_name="zstd"
package_version="1.5.7"
package_url="https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.gz"

package_dependencies=(
    glibc
)

package_build_system="custom"

package_build() {
    local make_args=(CC="$CC" prefix=/usr HAVE_ZLIB=0 HAVE_LZMA=0 HAVE_LZ4=0)
    cd "$SOURCE_DIR"
    make -j"$JOBS" "${make_args[@]}"
    make "${make_args[@]}" DESTDIR="$SYSROOT" install
}
