#!/bin/bash

set -e

merge_binaries() {
  X86DIR=$1
  ARMDIR=$2
  echo "Merging ARM64 binaries from $ARMDIR into fat binaries at $X86DIR..."

  IFS="
"
  pushd "$X86DIR"
  for X86BIN in $(find . \
    -path '*/CMakeFiles/*' -prune -o \
    -type f \
    \( -name '*.dylib' -o -name '*.a' -o -perm +111 \) \
    -print); do
    if file "$X86DIR/$X86BIN" | grep "Mach-O " >/dev/null; then
      ARMBIN="${ARMDIR}/${X86BIN}"
      echo "Merge $ARMBIN to $X86BIN..."
      lipo -create "$X86BIN" "$ARMBIN" -o "$X86BIN"
    fi
  done
  popd
}

merge_installations() {
  local X86DIR="$1" ARMDIR="$2" INSTALLDIR="$3"
  local SOURCE OTHER BIN COUNTERPART INSTALLED TYPE REL
  local IFS

  if [ ! -d "$X86DIR" ] || [ ! -d "$ARMDIR" ]; then
    echo "Missing staged installation: $X86DIR or $ARMDIR" >&2
    return 1
  fi

  for REL in include lib/pkgconfig; do
    if [ -e "$X86DIR/$REL" ] || [ -e "$ARMDIR/$REL" ]; then
      diff -qr "$X86DIR/$REL" "$ARMDIR/$REL" || {
        echo "Staged installation metadata differs: $REL" >&2
        return 1
      }
    fi
  done

  for SOURCE in "$X86DIR" "$ARMDIR"; do
    if [ "$SOURCE" = "$X86DIR" ]; then OTHER="$ARMDIR"; else OTHER="$X86DIR"; fi
    while IFS= read -r BIN; do
      TYPE=$(file "$BIN") || return 1
      if [[ "$TYPE" == *"Mach-O "* ]]; then
        COUNTERPART="$OTHER/${BIN#"$SOURCE/"}"
        if [ ! -f "$COUNTERPART" ] || ! file "$COUNTERPART" | grep -q 'Mach-O '; then
          echo "Missing Mach-O architecture counterpart: $COUNTERPART" >&2
          return 1
        fi
      fi
    done < <(find "$SOURCE" -type f)
  done

  merge_binaries "$X86DIR" "$ARMDIR"
  mkdir -p "$INSTALLDIR"
  cp -a "$X86DIR/." "$INSTALLDIR/"

  while IFS= read -r BIN; do
    TYPE=$(file "$BIN") || return 1
    if [[ "$TYPE" == *"Mach-O "* ]]; then
      INSTALLED="$INSTALLDIR/${BIN#"$X86DIR/"}"
      if ! lipo -verify_arch x86_64 "$INSTALLED" || ! lipo -verify_arch arm64 "$INSTALLED"; then
        echo "Installed binary is not universal: $INSTALLED" >&2
        return 1
      fi
    fi
  done < <(find "$X86DIR" -type f)
}

if [ "$#" -ne 1 ]; then
    echo "Syntax: $0 <output directory>"
    exit 1
fi

export MACOSX_DEPLOYMENT_TARGET=14.4

NPROCS="$(getconf _NPROCESSORS_ONLN)"
SCRIPTDIR=$(realpath $(dirname "${BASH_SOURCE[0]}"))
INSTALLDIR="$1"
if [ "${INSTALLDIR:0:1}" != "/" ]; then
	INSTALLDIR="$PWD/$INSTALLDIR"
fi

FREETYPE=2.15.0
HARFBUZZ=15.2.0
SDL3=3.4.22
ZSTD=1.5.6
LIBPNG=1.6.59
LIBJPEGTURBO=3.2.1
LIBWEBP=1.6.0
PLUTOSVG=0.0.8
# PlutoVG pin rationale:
# - selected as current upstream release
# - satisfies PlutoSVG 0.0.8 CMake requirement: find_package(plutovg 1.0.0 ...)
PLUTOVG=1.3.3
FFMPEG=9.1
MOLTENVK=1.4.2
QT=6.12.1
SHADERC=2026.3

CPUINFO=0d9e8c783663a96e299a6d9ee5ae5bb5ed96e07a
SPIRV_CROSS=vulkan-sdk-1.4.363.0

mkdir -p deps-build
cd deps-build

export PKG_CONFIG_PATH="$INSTALLDIR/lib/pkgconfig:$PKG_CONFIG_PATH"
export LDFLAGS="-L$INSTALLDIR/lib $LDFLAGS"
export CFLAGS="-I$INSTALLDIR/include $CFLAGS"
export CXXFLAGS="-I$INSTALLDIR/include $CXXFLAGS"
CMAKE_COMMON=(
	-DCMAKE_BUILD_TYPE=Release
	-DCMAKE_SHARED_LINKER_FLAGS="-dead_strip -dead_strip_dylibs"
	-DCMAKE_PREFIX_PATH="$INSTALLDIR"
	-DCMAKE_INSTALL_PREFIX="$INSTALLDIR"
	-DCMAKE_INSTALL_NAME_DIR="$INSTALLDIR/lib"
)
CMAKE_ARCH_X64=-DCMAKE_OSX_ARCHITECTURES="x86_64"
CMAKE_ARCH_ARM64=-DCMAKE_OSX_ARCHITECTURES="arm64"
CMAKE_ARCH_UNIVERSAL=-DCMAKE_OSX_ARCHITECTURES="x86_64;arm64"

cat > SHASUMS <<EOF
93cd47eb719c325107f2d3cf087d06299e944c3b48a40b55537302304dea1dd5  freetype-$FREETYPE.tar.xz
4e0a74d85b38a5ade5e4556e00d07fbfb9fa6b0ef24816949d46518fea89e2df  harfbuzz-$HARFBUZZ.tar.gz
2540302a1844ad2b2b501977abecfa850f265f97b78f065a712ab4074a89f5b5  libpng-$LIBPNG.tar.gz
c27ad72a68da151177929aa969ae773a2da5ac2af9ce946079314fdac8cece7f  libjpeg-turbo-$LIBJPEGTURBO.tar.gz
e4ab7009bf0629fd11982d4c2aa83964cf244cffba7347ecd39019a9e38c4564  libwebp-$LIBWEBP.tar.gz
60311d7eb782ba4db8dcf29c01c25e04071973a464a31dd96016dcdbe3ec9427  SDL3-$SDL3.tar.gz
8c29e06cf42aacc1eafc4077ae2ec6c6fcb96a626157e0593d5e82a34fd403c1  zstd-$ZSTD.tar.gz
1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433  ffmpeg-$FFMPEG.tar.xz
6864db532f1dbbdb621a8d0ec13f24edae318fd9269dd3dd0cdff791334bb1cb  v$MOLTENVK.tar.gz
cd837bb9fd631e20439a04eaa0c2f252f19ad92fdf5adf10229d0fbc2fab2d53  qtbase-everywhere-src-$QT.tar.xz
20a40732228cf0734c5b2335d4a816c1cab97dcdcc6d13073c0b1065e1c6c608  qtimageformats-everywhere-src-$QT.tar.xz
6a7157a9a0556a129ae6582c7fbe57a0d6c0b83083cfcbd38d5d4a93b30c46e1  qtsvg-everywhere-src-$QT.tar.xz
0d3d1a7eba32d1477f36211fb527c2c75f60cb10f3ddc41fdb804fd94147b640  qttools-everywhere-src-$QT.tar.xz
5d537a0b849df9a0586fb20435ce232bc3e21e95025134f6ea8f5cc19622158a  qttranslations-everywhere-src-$QT.tar.xz
5df2d76b52acb005e5b8df27fccbf7e4848a45f14bb21d1f85c2f77e4684038c  cpuinfo-$CPUINFO.tar.gz
49d5cfe772d3aa10cd4879f2f6e189f5083c08e4c8ea01bf3d5b87c97dfca7d2  plutosvg-$PLUTOSVG.tar.gz
2b0d17a6e016f47b86f9c00e2cb82600041b1ea1f7d2a00c2d46ae542cbfed3c  plutovg-$PLUTOVG.tar.gz
ee493ccf1b3038b4ef2fe024664c5eb2dc4bcc1f6b05b33e3909de0e19c81024  shaderc-$SHADERC.tar.gz
EOF

curl -L \
	-o "freetype-$FREETYPE.tar.xz" "https://sourceforge.net/projects/freetype/files/freetype2/$FREETYPE/freetype-$FREETYPE.tar.xz/download" \
	-o "harfbuzz-$HARFBUZZ.tar.gz" "https://github.com/harfbuzz/harfbuzz/archive/refs/tags/$HARFBUZZ.tar.gz" \
	-o "libpng-$LIBPNG.tar.gz" "https://github.com/pnggroup/libpng/archive/refs/tags/v$LIBPNG.tar.gz" \
	-O "https://github.com/libjpeg-turbo/libjpeg-turbo/releases/download/$LIBJPEGTURBO/libjpeg-turbo-$LIBJPEGTURBO.tar.gz" \
	-O "https://storage.googleapis.com/downloads.webmproject.org/releases/webp/libwebp-$LIBWEBP.tar.gz" \
	-O "https://github.com/libsdl-org/SDL/releases/download/release-$SDL3/SDL3-$SDL3.tar.gz" \
	-O "https://github.com/facebook/zstd/releases/download/v$ZSTD/zstd-$ZSTD.tar.gz" \
	-O "https://ffmpeg.org/releases/ffmpeg-$FFMPEG.tar.xz" \
	-O "https://github.com/KhronosGroup/MoltenVK/archive/refs/tags/v$MOLTENVK.tar.gz" \
	-O "https://download.qt.io/official_releases/qt/${QT%.*}/$QT/submodules/qtbase-everywhere-src-$QT.tar.xz" \
	-O "https://download.qt.io/official_releases/qt/${QT%.*}/$QT/submodules/qtimageformats-everywhere-src-$QT.tar.xz" \
	-O "https://download.qt.io/official_releases/qt/${QT%.*}/$QT/submodules/qtsvg-everywhere-src-$QT.tar.xz" \
	-O "https://download.qt.io/official_releases/qt/${QT%.*}/$QT/submodules/qttools-everywhere-src-$QT.tar.xz" \
	-O "https://download.qt.io/official_releases/qt/${QT%.*}/$QT/submodules/qttranslations-everywhere-src-$QT.tar.xz" \
	-o "cpuinfo-$CPUINFO.tar.gz" "https://github.com/pytorch/cpuinfo/archive/$CPUINFO.tar.gz" \
	-o "plutosvg-$PLUTOSVG.tar.gz" "https://github.com/sammycage/plutosvg/archive/refs/tags/v$PLUTOSVG.tar.gz" \
	-o "plutovg-$PLUTOVG.tar.gz" "https://github.com/sammycage/plutovg/archive/refs/tags/v$PLUTOVG.tar.gz" \
	-o "shaderc-$SHADERC.tar.gz" "https://github.com/google/shaderc/archive/refs/tags/v$SHADERC.tar.gz"
shasum -a 256 --check SHASUMS

# Have to clone with git, because it does version detection.
if [ ! -d "SPIRV-Cross" ]; then
  git clone https://github.com/KhronosGroup/SPIRV-Cross/ -b $SPIRV_CROSS --depth 1
fi

echo "Installing libpng..."
rm -fr "libpng-$LIBPNG"
tar xf "libpng-$LIBPNG.tar.gz"
cd "libpng-$LIBPNG"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_X64" \
	-DBUILD_SHARED_LIBS=ON \
	-DPNG_TESTS=OFF \
	-DPNG_FRAMEWORK=OFF \
	-B build
make -C build "-j$NPROCS"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_ARM64" \
	-DBUILD_SHARED_LIBS=ON \
	-DPNG_TESTS=OFF \
	-DPNG_ARM_NEON=on \
	-DPNG_FRAMEWORK=OFF \
	-B build-arm64
make -C build-arm64 "-j$NPROCS"
merge_binaries $(realpath build) $(realpath build-arm64)
make -C build install
cd ..

echo "Building libjpeg..."
rm -fr "libjpeg-turbo-$LIBJPEGTURBO"
tar xf "libjpeg-turbo-$LIBJPEGTURBO.tar.gz"
cd "libjpeg-turbo-$LIBJPEGTURBO"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_X64" \
	-DENABLE_STATIC=OFF \
	-DENABLE_SHARED=ON \
	-DWITH_TURBOJPEG=OFF \
	-DWITH_TOOLS=OFF \
	-DWITH_TESTS=OFF \
	-B build
make -C build "-j$NPROCS"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_ARM64" \
	-DENABLE_STATIC=OFF \
	-DENABLE_SHARED=ON \
	-DWITH_TURBOJPEG=OFF \
	-DWITH_TOOLS=OFF \
	-DWITH_TESTS=OFF \
	-B build-arm64
make -C build-arm64 "-j$NPROCS"
merge_binaries $(realpath build) $(realpath build-arm64)
make -C build install
cd ..

echo "Installing Zstd..."
rm -fr "zstd-$ZSTD"
tar xf "zstd-$ZSTD.tar.gz"
cd "zstd-$ZSTD"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_X64" \
	-DBUILD_SHARED_LIBS=ON \
	-DZSTD_BUILD_PROGRAMS=OFF \
	-B build-dir build/cmake
make -C build-dir "-j$NPROCS"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_ARM64" \
	-DBUILD_SHARED_LIBS=ON \
	-DZSTD_BUILD_PROGRAMS=OFF \
	-B build-dir-arm64 build/cmake
make -C build-dir-arm64 "-j$NPROCS"
merge_binaries $(realpath build-dir) $(realpath build-dir-arm64)
make -C build-dir install
cd ..

echo "Building FreeType without HarfBuzz..."
rm -fr "freetype-$FREETYPE"
tar xf "freetype-$FREETYPE.tar.xz"
cd "freetype-$FREETYPE"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" \
	-DBUILD_SHARED_LIBS=ON \
	-DFT_REQUIRE_ZLIB=ON \
	-DFT_REQUIRE_PNG=ON \
	-DFT_DISABLE_BZIP2=TRUE \
	-DFT_DISABLE_BROTLI=TRUE \
	-DFT_DISABLE_HARFBUZZ=TRUE \
	-B build
cmake --build build --parallel
cmake --install build
cd ..

echo "Building HarfBuzz..."
rm -fr "harfbuzz-$HARFBUZZ"
tar xf "harfbuzz-$HARFBUZZ.tar.gz"
cd "harfbuzz-$HARFBUZZ"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" \
	-DBUILD_SHARED_LIBS=ON \
	-DHB_BUILD_UTILS=OFF \
	-DHB_BUILD_RASTER=OFF \
	-DHB_BUILD_VECTOR=OFF \
	-DHB_BUILD_GPU=OFF \
	-B build
cmake --build build --parallel
cmake --install build
cd ..

echo "Building FreeType with HarfBuzz..."
rm -fr "freetype-$FREETYPE"
tar xf "freetype-$FREETYPE.tar.xz"
cd "freetype-$FREETYPE"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" \
	-DBUILD_SHARED_LIBS=ON \
	-DFT_REQUIRE_ZLIB=ON \
	-DFT_REQUIRE_PNG=ON \
	-DFT_DISABLE_BZIP2=TRUE \
	-DFT_DISABLE_BROTLI=TRUE \
	-DFT_REQUIRE_HARFBUZZ=TRUE \
	-B build
cmake --build build --parallel
cmake --install build
cd ..

echo "Installing WebP..."
# libwebp 1.6.0 cannot configure a universal build with SIMD enabled.
# Build each architecture separately and merge the staged installations.
# TODO: Retry a direct universal build when a release includes the upstream fix.
rm -fr "libwebp-$LIBWEBP"
tar xf "libwebp-$LIBWEBP.tar.gz"
cd "libwebp-$LIBWEBP"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_X64" \
	-DWEBP_BUILD_ANIM_UTILS=OFF \
	-DWEBP_BUILD_CWEBP=OFF \
	-DWEBP_BUILD_DWEBP=OFF \
	-DWEBP_BUILD_GIF2WEBP=OFF \
	-DWEBP_BUILD_IMG2WEBP=OFF \
	-DWEBP_BUILD_VWEBP=OFF \
	-DWEBP_BUILD_WEBPINFO=OFF \
	-DWEBP_BUILD_WEBPMUX=OFF \
	-DWEBP_BUILD_EXTRAS=OFF \
	-DBUILD_SHARED_LIBS=ON \
	-B build
make -C build "-j$NPROCS"
echo "Staging x86_64 build..."
X86_STAGE="$PWD/stage-x86_64"
DESTDIR="$X86_STAGE" cmake --install build
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_ARM64" \
	-DWEBP_BUILD_ANIM_UTILS=OFF \
	-DWEBP_BUILD_CWEBP=OFF \
	-DWEBP_BUILD_DWEBP=OFF \
	-DWEBP_BUILD_GIF2WEBP=OFF \
	-DWEBP_BUILD_IMG2WEBP=OFF \
	-DWEBP_BUILD_VWEBP=OFF \
	-DWEBP_BUILD_WEBPINFO=OFF \
	-DWEBP_BUILD_WEBPMUX=OFF \
	-DWEBP_BUILD_EXTRAS=OFF \
	-DBUILD_SHARED_LIBS=ON \
	-B build-arm64
make -C build-arm64 "-j$NPROCS"
echo "Staging arm64 build..."
ARM_STAGE="$PWD/stage-arm64"
DESTDIR="$ARM_STAGE" cmake --install build-arm64
echo "Creating universal build..."
merge_installations "$X86_STAGE$INSTALLDIR" "$ARM_STAGE$INSTALLDIR" "$INSTALLDIR"
cd ..

echo "Installing SDL3..."
rm -fr "SDL3-$SDL3"
tar xf "SDL3-$SDL3.tar.gz"
cd "SDL3-$SDL3"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" \
	-DSDL_X11=OFF \
	-DBUILD_SHARED_LIBS=ON \
	-DSDL_TESTS=OFF \
	-DSDL_TEST_LIBRARY=OFF \
	-B build \
	-G Ninja
cmake --build build --parallel "$NPROCS"
cmake --install build
cd ..

echo "Installing FFmpeg..."
# Have to handle creating universial builds manually with lipo
rm -fr "ffmpeg-$FFMPEG"
tar xf "ffmpeg-$FFMPEG.tar.xz"
cd "ffmpeg-$FFMPEG"
mkdir build
cd build
LDFLAGS="-dead_strip $LDFLAGS" CFLAGS="-Os $CFLAGS" CXXFLAGS="-Os $CXXFLAGS" \
	../configure --prefix="$INSTALLDIR" \
	--enable-cross-compile --arch=x86_64 --cc='clang -arch x86_64' --cxx='clang++ -arch x86_64' --disable-x86asm \
	--disable-all --disable-autodetect --disable-static --enable-shared \
	--enable-avcodec --enable-avformat --enable-avutil --enable-swresample --enable-swscale \
	--enable-audiotoolbox --enable-videotoolbox \
	--enable-encoder=ffv1,qtrle,pcm_s16be,pcm_s16le,*_at,*_videotoolbox \
	--enable-muxer=avi,matroska,mov,mp3,mp4,wav \
	--enable-protocol=file
make "-j$NPROCS"
cd ..
echo "Staging x86_64 build..."
X86_STAGE="$PWD/stage-x86_64"
DESTDIR="$X86_STAGE" make -C build INSTALL_NAME_DIR="$INSTALLDIR/lib" install
mkdir build-arm64
cd build-arm64
LDFLAGS="-dead_strip $LDFLAGS" CFLAGS="-Os $CFLAGS" CXXFLAGS="-Os $CXXFLAGS" \
	../configure --prefix="$INSTALLDIR" \
	--enable-cross-compile --arch=arm64 --cc='clang -arch arm64' --cxx='clang++ -arch arm64' --disable-x86asm \
	--disable-all --disable-autodetect --disable-static --enable-shared \
	--enable-avcodec --enable-avformat --enable-avutil --enable-swresample --enable-swscale \
	--enable-audiotoolbox --enable-videotoolbox \
	--enable-encoder=ffv1,qtrle,pcm_s16be,pcm_s16le,*_at,*_videotoolbox \
	--enable-muxer=avi,matroska,mov,mp3,mp4,wav \
	--enable-protocol=file
make "-j$NPROCS"
cd ..
echo "Staging arm64 build..."
ARM_STAGE="$PWD/stage-arm64"
DESTDIR="$ARM_STAGE" make -C build-arm64 INSTALL_NAME_DIR="$INSTALLDIR/lib" install
echo "Creating universal build..."
merge_installations "$X86_STAGE$INSTALLDIR" "$ARM_STAGE$INSTALLDIR" "$INSTALLDIR"
cd ..

# MoltenVK already builds universal binaries, nothing special to do here.
echo "Installing MoltenVK..."
rm -fr "MoltenVK-${MOLTENVK}"
tar xf "v$MOLTENVK.tar.gz"
cd "MoltenVK-${MOLTENVK}"
./fetchDependencies --macos
make macos
cp Package/Latest/MoltenVK/dynamic/dylib/macOS/libMoltenVK.dylib "$INSTALLDIR/lib/"
cd ..

echo "Installing Qt Base..."
rm -fr "qtbase-everywhere-src-$QT"
tar xf "qtbase-everywhere-src-$QT.tar.xz"
cd "qtbase-everywhere-src-$QT"

# macdeployqt skips qsvg without a direct QtSvg link, although PSX uses it through icon engines.
patch -u src/tools/macdeployqt/shared/shared.cpp <<EOF
--- shared.cpp
+++ shared.cpp
@@ -1167,14 +1167,8 @@
         addPlugins(QStringLiteral("networkinformation"));
     }

-    // All image formats (svg if QtSvg is used)
-    const bool usesSvg = deploymentInfo.containsModule("Svg", libInfix);
-    addPlugins(QStringLiteral("imageformats"), [usesSvg](const QString &lib) {
-        if (lib.contains(QStringLiteral("qsvg")) && !usesSvg)
-            return false;
-        return true;
-    });
-
+    // All image formats
+    addPlugins(QStringLiteral("imageformats"));
     addPlugins(QStringLiteral("iconengines"));

     // Platforminputcontext plugins if QtGui is in use
EOF

cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" \
	-DFEATURE_dbus=OFF \
	-DFEATURE_framework=OFF \
	-DFEATURE_icu=OFF \
	-DFEATURE_opengl=OFF \
	-DFEATURE_sql=OFF \
	-DFEATURE_gssapi=OFF \
	-DFEATURE_system_png=ON \
	-DFEATURE_system_jpeg=ON \
	-DFEATURE_system_zlib=ON \
	-DFEATURE_system_freetype=ON \
	-DFEATURE_system_harfbuzz=ON \
	-B build
make -C build "-j$NPROCS"
make -C build install
cd ..

echo "Installing Qt SVG..."
rm -fr "qtsvg-everywhere-src-$QT"
tar xf "qtsvg-everywhere-src-$QT.tar.xz"
cd "qtsvg-everywhere-src-$QT"
mkdir build
cd build
"$INSTALLDIR/bin/qt-configure-module" .. -- "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL"
make "-j$NPROCS"
make install
cd ../..

echo "Installing Qt Image Formats..."
rm -fr "qtimageformats-everywhere-src-$QT"
tar xf "qtimageformats-everywhere-src-$QT.tar.xz"
cd "qtimageformats-everywhere-src-$QT"
mkdir build
cd build
"$INSTALLDIR/bin/qt-configure-module" .. -- "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" -DFEATURE_system_webp=ON
make "-j$NPROCS"
make install
cd ../..

echo "Installing Qt Tools..."
rm -fr "qttools-everywhere-src-$QT"
tar xf "qttools-everywhere-src-$QT.tar.xz"
cd "qttools-everywhere-src-$QT"
mkdir build
cd build
"$INSTALLDIR/bin/qt-configure-module" .. -- "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" -DFEATURE_assistant=OFF -DFEATURE_clang=OFF -DFEATURE_designer=ON -DFEATURE_kmap2qmap=OFF -DFEATURE_linguist=ON -DFEATURE_pixeltool=OFF -DFEATURE_pkg_config=OFF -DFEATURE_qev=OFF -DFEATURE_qtattributionsscanner=OFF -DFEATURE_qtdiag=OFF -DFEATURE_qtplugininfo=OFF
make "-j$NPROCS"
make install
cd ../..

echo "Installing Qt Translations..."
rm -fr "qttranslations-everywhere-src-$QT"
tar xf "qttranslations-everywhere-src-$QT.tar.xz"
cd "qttranslations-everywhere-src-$QT"
mkdir build
cd build
"$INSTALLDIR/bin/qt-configure-module" .. -- "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL"
make "-j$NPROCS"
make install
cd ../..

echo "Building shaderc..."
rm -fr "shaderc-$SHADERC"
tar xf "shaderc-$SHADERC.tar.gz"
cd "shaderc-$SHADERC"
./utils/git-sync-deps
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" \
	-DSHADERC_SKIP_TESTS=ON \
	-DSHADERC_SKIP_EXAMPLES=ON \
	-DSHADERC_SKIP_COPYRIGHT_CHECK=ON \
	-B build
make -C build "-j$NPROCS"
make -C build install
cd ..

echo "Building SPIRV-Cross..."
cd SPIRV-Cross
rm -fr build
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" \
	-DSPIRV_CROSS_SHARED=ON \
	-DSPIRV_CROSS_STATIC=OFF \
	-DSPIRV_CROSS_CLI=OFF \
	-DSPIRV_CROSS_ENABLE_TESTS=OFF \
	-DSPIRV_CROSS_ENABLE_GLSL=ON \
	-DSPIRV_CROSS_ENABLE_HLSL=OFF \
	-DSPIRV_CROSS_ENABLE_MSL=ON \
	-DSPIRV_CROSS_ENABLE_CPP=OFF \
	-DSPIRV_CROSS_ENABLE_REFLECT=OFF \
	-DSPIRV_CROSS_ENABLE_C_API=ON \
	-DSPIRV_CROSS_ENABLE_UTIL=ON \
	-B build
cmake --build build --parallel
cmake --install build
cd ..

echo "Building cpuinfo..."
rm -fr "cpuinfo-$CPUINFO"
tar xf "cpuinfo-$CPUINFO.tar.gz"
cd "cpuinfo-$CPUINFO"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_X64" \
	-DCPUINFO_LIBRARY_TYPE=shared \
	-DCPUINFO_RUNTIME_TYPE=shared \
	-DCPUINFO_LOG_LEVEL=error \
	-DCPUINFO_LOG_TO_STDIO=ON \
	-DCPUINFO_BUILD_TOOLS=OFF \
	-DCPUINFO_BUILD_UNIT_TESTS=OFF \
	-DCPUINFO_BUILD_MOCK_TESTS=OFF \
	-DCPUINFO_BUILD_BENCHMARKS=OFF \
	-DUSE_SYSTEM_LIBS=ON \
	-B build
make -C build "-j$NPROCS"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_ARM64" \
	-DCPUINFO_LIBRARY_TYPE=shared \
	-DCPUINFO_RUNTIME_TYPE=shared \
	-DCPUINFO_LOG_LEVEL=error \
	-DCPUINFO_LOG_TO_STDIO=ON \
	-DCPUINFO_BUILD_TOOLS=OFF \
	-DCPUINFO_BUILD_UNIT_TESTS=OFF \
	-DCPUINFO_BUILD_MOCK_TESTS=OFF \
	-DCPUINFO_BUILD_BENCHMARKS=OFF \
	-DUSE_SYSTEM_LIBS=ON \
	-B build-arm64
make -C build-arm64 "-j$NPROCS"
merge_binaries $(realpath build) $(realpath build-arm64)
make -C build install
cd ..

echo "Building plutovg..."
rm -fr "plutovg-$PLUTOVG"
tar xf "plutovg-$PLUTOVG.tar.gz"
cd "plutovg-$PLUTOVG"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" \
	-DBUILD_SHARED_LIBS=ON \
	-DPLUTOVG_BUILD_EXAMPLES=OFF \
	-B build \
	-G Ninja
cmake --build build --parallel
ninja -C build install
cd ..

echo "Building plutosvg..."
rm -fr "plutosvg-$PLUTOSVG"
tar xf "plutosvg-$PLUTOSVG.tar.gz"
cd "plutosvg-$PLUTOSVG"
cmake "${CMAKE_COMMON[@]}" "$CMAKE_ARCH_UNIVERSAL" \
	-DBUILD_SHARED_LIBS=ON \
	-DPLUTOSVG_BUILD_EXAMPLES=OFF \
	-B build \
	-G Ninja
cmake --build build --parallel
ninja -C build install
cd ..

echo "Cleaning up..."
cd ..
rm -rf deps-build
