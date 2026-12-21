package_name="libcap"
package_version="2.73"
package_url="https://cdn.kernel.org/pub/linux/libs/security/linux-privs/libcap2/libcap-2.73.tar.xz"

package_dependencies=(
    glibc
)

package_build_system="custom"

package_build() {
    local make_args=(CC="$CC" BUILD_CC="$CC_FOR_BUILD" PAM_CAP=no GOLANG=no prefix=/usr lib=lib)
    cd "$SOURCE_DIR"
    make -j"$JOBS" "${make_args[@]}"
    make "${make_args[@]}" DESTDIR="$SYSROOT" install
}
