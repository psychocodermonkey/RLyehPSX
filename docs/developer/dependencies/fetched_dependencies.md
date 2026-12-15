# Fetched Dependencies

This inventory covers sources explicitly pinned and fetched by [`build-dependencies-mac.sh`](../../../scripts/deps/build-dependencies-mac.sh), [`build-dependencies-linux.sh`](../../../scripts/deps/build-dependencies-linux.sh), and [`build-ffmpeg-linux.sh`](../../../scripts/deps/build-ffmpeg-linux.sh).

Versions are script pins, not a claim about the currently installed `deps/` directory or a system package. The scripts verify downloaded archives with SHA-256 checksums; SPIRV-Cross is cloned at a named tag, and libaom is checked out at a pinned commit instead.

| Name | Current version/pin | Platform | Source | License | Modifications | Upstream |
|---|---|---|---|---|---|---|
| FreeType | 2.15.0 | Both | Fetched | FreeType License or GPL-2.0 | No | [freetype/freetype](https://gitlab.freedesktop.org/freetype/freetype) |
| HarfBuzz | 15.2.0 | Both | Fetched | MIT-style | No | [harfbuzz/harfbuzz](https://github.com/harfbuzz/harfbuzz) |
| libjpeg-turbo | 3.2.1 | Both | Fetched | IJG, BSD-3-Clause, and Zlib (file-specific) | No | [libjpeg-turbo/libjpeg-turbo](https://github.com/libjpeg-turbo/libjpeg-turbo) |
| libpng | 1.6.59 | Both | Fetched | libpng-2.0 | No | [pnggroup/libpng](https://github.com/pnggroup/libpng) |
| libwebp | 1.6.0 | Both | Fetched | BSD-3-Clause | No | [webmproject/libwebp](https://chromium.googlesource.com/webm/libwebp) |
| SDL3 | 3.4.22 | Both | Fetched | Zlib | No | [libsdl-org/SDL](https://github.com/libsdl-org/SDL) |
| Zstandard | 1.5.6 | Both | Fetched | BSD-2-Clause or GPL-2.0 | No | [facebook/zstd](https://github.com/facebook/zstd) |
| FFmpeg | 9.1 | Both | Fetched | LGPL-2.1-or-later; component/build terms vary | No | [FFmpeg/FFmpeg](https://github.com/FFmpeg/FFmpeg) |
| LAME | 3.100 | Linux | Fetched | LGPL-2.0-or-later | No | [LAME Project](https://lame.sourceforge.io/) |
| libvpx | 1.17.0 | Linux | Fetched | BSD-3-Clause | No | [webmproject/libvpx](https://github.com/webmproject/libvpx) |
| fdk-aac-stripped | [`0fc0e0e`](https://gitlab.freedesktop.org/wtaymans/fdk-aac-stripped/-/commit/0fc0e0e0b89de3becd5f099eae725f13eeecc0d1) | Linux | Fetched | Fraunhofer FDK AAC Codec License (custom) | No | [wtaymans/fdk-aac-stripped](https://gitlab.freedesktop.org/wtaymans/fdk-aac-stripped) |
| libaom | [`fc5cf6a`](https://aomedia.googlesource.com/aom/+/fc5cf6a132697487fbaa9965b249012e0238768f) (v3.12.1) | Linux | Fetched (Git) | BSD-2-Clause; Alliance for Open Media Patent License 1.0 | No | [aomedia/aom](https://aomedia.googlesource.com/aom/) |
| libogg | 1.3.5 | Linux | Fetched | BSD-like | No | [xiph/ogg](https://github.com/xiph/ogg) |
| libvorbis | 1.3.7 | Linux | Fetched | BSD-like (libraries) | No | [xiph/vorbis](https://github.com/xiph/vorbis) |
| libtheora | 1.1.1 | Linux | Fetched | BSD-3-Clause | No | [xiph/theora](https://github.com/xiph/theora) |
| FLAC | 1.5.0 | Linux | Fetched | BSD-like (libraries); GPL (tools and plugins) | No | [xiph/flac](https://github.com/xiph/flac) |
| Speex | 1.2.0 | Linux | Fetched | BSD-like | No | [xiph/speex](https://github.com/xiph/speex) |
| AMF headers | 1.5.3 | Linux | Fetched | MIT | No | [GPUOpen-LibrariesAndSDKs/AMF](https://github.com/GPUOpen-LibrariesAndSDKs/AMF) |
| Opus | 1.5.2 | Linux | Fetched | BSD-3-Clause | No | [xiph/opus](https://github.com/xiph/opus) |
| SVT-AV1 | 4.3.1 | Linux | Fetched | BSD-3-Clause Clear; Alliance for Open Media Patent License 1.0 | No | [AOMediaCodec/SVT-AV1](https://github.com/AOMediaCodec/SVT-AV1) |
| MoltenVK | 1.4.2 | macOS | Fetched | Apache-2.0 | No | [KhronosGroup/MoltenVK](https://github.com/KhronosGroup/MoltenVK) |
| Qt Base | 6.12.1 | Both | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | Yes | [qt/qtbase](https://github.com/qt/qtbase) |
| Qt Image Formats | 6.12.1 | Both | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | No | [qt/qtimageformats](https://github.com/qt/qtimageformats) |
| Qt SVG | 6.12.1 | Both | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | No | [qt/qtsvg](https://github.com/qt/qtsvg) |
| Qt Tools | 6.12.1 | Both | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | No | [qt/qttools](https://github.com/qt/qttools) |
| Qt Translations | 6.12.1 | Both | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | No | [qt/qttranslations](https://github.com/qt/qttranslations) |
| Qt Wayland | 6.12.1 | Linux | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | No | [qt/qtwayland](https://github.com/qt/qtwayland) |
| libbacktrace | [`0b9b49c`](https://github.com/ianlancetaylor/libbacktrace/commit/0b9b49cf4a2c9229fc052d6716e1528b2f23e91a) | Linux | Fetched | BSD-3-Clause | No | [ianlancetaylor/libbacktrace](https://github.com/ianlancetaylor/libbacktrace) |
| cpuinfo | [`0d9e8c7`](https://github.com/pytorch/cpuinfo/commit/0d9e8c783663a96e299a6d9ee5ae5bb5ed96e07a) | Both | Fetched | BSD-2-Clause | No | [pytorch/cpuinfo](https://github.com/pytorch/cpuinfo) |
| PlutoSVG | 0.0.8 | Both | Fetched | MIT | No | [sammycage/plutosvg](https://github.com/sammycage/plutosvg) |
| PlutoVG | 1.3.3 | Both | Fetched | MIT | No | [sammycage/plutovg](https://github.com/sammycage/plutovg) |
| shaderc | 2026.3 | Both | Fetched | Apache-2.0; synced dependencies have separate terms | No | [google/shaderc](https://github.com/google/shaderc) |
| SPIRV-Cross | `vulkan-sdk-1.4.363.0` | Both | Fetched (Git) | Apache-2.0 | No | [KhronosGroup/SPIRV-Cross](https://github.com/KhronosGroup/SPIRV-Cross) |

## Modification and pin notes

- **Yes** means a script applies a change to fetched third-party source. **No** means no such change is visible in these scripts; it does not prove the upstream archive or its transitive dependencies are unmodified. Build options and installation steps do not count as source modifications.
- Qt Base is patched on both platforms: macOS changes `macdeployqt` so it copies the SVG image-format plugin even without a direct QtSvg link; Linux applies [`qtbase-disable-pcre2-jit.patch`](../../../scripts/deps/qtbase-disable-pcre2-jit.patch).
- The macOS script fetches FFmpeg source and builds shared libraries. The Linux FFmpeg helper builds FFmpeg separately with the dependencies listed above. The repository also vendors FFmpeg headers; see the [vendored inventory](vendored_dependencies.md).
- The scripts call shaderc's `utils/git-sync-deps` and MoltenVK's `fetchDependencies`. Those commands acquire further upstream sources whose pins are defined by the downloaded upstream trees, rather than directly in these scripts. They need a separate transitive-dependency audit for a full build bill of materials.
- PlutoVG 1.3.3 is a deliberate compatibility pin for PlutoSVG 0.0.8, as recorded in both scripts. The version and license columns summarize primary projects; packages with bundled code or mixed licenses need file-level review before distribution.
