PKG_CODE="SSTngh2"
VERSION="1.68.1"
URL="https://github.com/nghttp2/nghttp2/releases/download/v1.68.1/nghttp2-1.68.1.tar.gz"
SHA256="ceb434c1f9dfe2a9d305b6b797786fb9227484dfa88508d14ca1c50263db55d3"

build_nghttp2() {
    banner "Building: nghttp2 ${VERSION}"
    local dest="${STAGING}/nghttp2"
    rm -rf "$dest" "${WORK}/nghttp2-${VERSION}"

    download "${URL}" "${SOURCES}/nghttp2-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/nghttp2-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/nghttp2-${VERSION}.tar.gz"

    # UPSTREAM BUG (nghttp2 1.68.1): lib/nghttp2_hd.c uses SIZE_MAX without
    # including <stdint.h>. Works on systems where stdint.h is transitively
    # included by another header; breaks on Solaris 7. Remove this patch
    # once upstream adds the include.
    sed -i '33i#include <stdint.h>' \
        "${WORK}/nghttp2-${VERSION}/lib/nghttp2_hd.c"

    std_cross_build nghttp2 "${WORK}/nghttp2-${VERSION}" "$dest" \
        --enable-lib-only \
        --disable-static

    # Stage headers, libs, and pkgconfig for downstream
    cp -rP "${dest}${PREFIX}/lib"/libnghttp2.* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${dest}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${dest}${PREFIX}/lib/pkgconfig"/libnghttp2.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/nghttp2"
}
