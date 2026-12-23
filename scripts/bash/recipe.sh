package_name="bash"
package_version="5.3"
package_url="https://ftpmirror.gnu.org/bash/bash-5.3.tar.gz"

package_dependencies=(
    ncurses
)

package_build_system="autotools"

package_configure_args=(
    --prefix=/usr
    --host="$TARGET"
    --without-bash-malloc
    --docdir="/usr/share/doc/bash-$package_version"
)

package_prepare() {
    local build_triplet
    build_triplet="$(sh "$SOURCE_DIR/support/config.guess")"
    package_configure_args+=("--build=$build_triplet")
    # Force bash to link against target libncursesw instead of host libtermcap/libtinfo.
    export bash_cv_termcap_lib=libncursesw
}

package_make_args=(
    -j"$JOBS"
)

package_install_target="install"
