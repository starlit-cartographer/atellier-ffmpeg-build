#!/usr/bin/env bash
# atellier-ffmpeg-build — produces the static LGPL ffmpeg binary shipped
# inside atellier-the-Mac-app. See README.md for the LGPL compliance
# posture.
#
# Usage:
#   ./build.sh                # universal-arch build, latest pinned ffmpeg
#   ./build.sh --version 7.1
#   ./build.sh --arch arm64
#   ./build.sh --arch x86_64

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

FFMPEG_VERSION_DEFAULT="7.1.1"
ARCH_DEFAULT="universal"   # arm64 | x86_64 | universal

ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$ROOT/build"
DIST_DIR="$ROOT/dist"
SRC_DIR="$BUILD_DIR/ffmpeg-src"

FFMPEG_VERSION="$FFMPEG_VERSION_DEFAULT"
ARCH="$ARCH_DEFAULT"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --version)     FFMPEG_VERSION="$2"; shift 2 ;;
        --arch)        ARCH="$2"; shift 2 ;;
        -h|--help)
            echo "Usage: $0 [--version <ffmpeg-version>] [--arch arm64|x86_64|universal]"
            exit 0
            ;;
        *)
            echo "unknown option: $1" >&2
            exit 1
            ;;
    esac
done

# ---------------------------------------------------------------------------
# Configure flags (atellier decision 3)
# ---------------------------------------------------------------------------

CONFIGURE_FLAGS=(
    --disable-shared --enable-static
    --disable-gpl --disable-nonfree
    --enable-protocol=https,hls,file,tcp,tls
    --enable-demuxer=hls,mov,mp4,matroska
    --enable-muxer=mp4,mov
    --enable-decoder=h264,aac,mp3,opus
    --enable-encoder=aac,pcm_s16le
    --enable-parser=h264,aac
    --enable-bsf=aac_adtstoasc
    --disable-doc --disable-debug
)

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

say() { printf '[atellier-ffmpeg-build] %s\n' "$*"; }

fetch_source() {
    mkdir -p "$BUILD_DIR"
    if [[ ! -d "$SRC_DIR" ]]; then
        local tarball="$BUILD_DIR/ffmpeg-${FFMPEG_VERSION}.tar.xz"
        if [[ ! -f "$tarball" ]]; then
            say "Downloading ffmpeg ${FFMPEG_VERSION}…"
            curl -fSL --progress-bar -o "$tarball" \
                "https://ffmpeg.org/releases/ffmpeg-${FFMPEG_VERSION}.tar.xz"
        fi
        say "Extracting…"
        tar -xf "$tarball" -C "$BUILD_DIR"
        mv "$BUILD_DIR/ffmpeg-${FFMPEG_VERSION}" "$SRC_DIR"
    fi
}

build_one_arch() {
    local arch="$1"
    local prefix="$BUILD_DIR/install-${arch}"

    say "Building for arch=${arch}…"
    rm -rf "$BUILD_DIR/work-${arch}"
    mkdir -p "$BUILD_DIR/work-${arch}"
    pushd "$BUILD_DIR/work-${arch}" >/dev/null

    "$SRC_DIR/configure" \
        --prefix="$prefix" \
        --arch="$arch" \
        --target-os=darwin \
        --enable-cross-compile \
        --cc="clang -arch ${arch}" \
        --extra-cflags="-arch ${arch} -mmacosx-version-min=14.0" \
        --extra-ldflags="-arch ${arch} -mmacosx-version-min=14.0" \
        "${CONFIGURE_FLAGS[@]}"

    make -j"$(sysctl -n hw.ncpu)"
    make install
    popd >/dev/null
}

lipo_universal() {
    local arm_bin="$BUILD_DIR/install-arm64/bin/ffmpeg"
    local x86_bin="$BUILD_DIR/install-x86_64/bin/ffmpeg"
    local out="$DIST_DIR/ffmpeg"
    mkdir -p "$DIST_DIR"
    say "Combining arm64 + x86_64 into universal binary…"
    lipo -create "$arm_bin" "$x86_bin" -output "$out"
    file "$out"
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

mkdir -p "$DIST_DIR"
fetch_source

case "$ARCH" in
    arm64|x86_64)
        build_one_arch "$ARCH"
        cp "$BUILD_DIR/install-${ARCH}/bin/ffmpeg" "$DIST_DIR/ffmpeg"
        ;;
    universal)
        build_one_arch arm64
        build_one_arch x86_64
        lipo_universal
        ;;
    *)
        echo "unknown arch: $ARCH" >&2
        exit 1
        ;;
esac

OUT_BIN="$DIST_DIR/ffmpeg"
say "Done. $(file "$OUT_BIN")"
say "Size: $(du -h "$OUT_BIN" | awk '{print $1}')"

# Tar it up for distribution alongside the atellier-swift release
TAG="atellier-ffmpeg-${FFMPEG_VERSION}-${ARCH}"
( cd "$DIST_DIR" && tar -czf "${TAG}.tar.gz" ffmpeg )
say "Wrote $DIST_DIR/${TAG}.tar.gz"
