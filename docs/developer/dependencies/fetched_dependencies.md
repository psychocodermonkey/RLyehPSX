# Fetched Dependencies

This inventory covers sources explicitly pinned and fetched by [`build-dependencies-mac.sh`](../../../scripts/deps/build-dependencies-mac.sh) and [`build-dependencies-linux.sh`](../../../scripts/deps/build-dependencies-linux.sh).

Versions are script pins, not a claim about the currently installed `deps/` directory or a system package. The scripts verify downloaded archives with SHA-256 checksums; SPIRV-Cross is cloned at a named tag instead.

| Name | Current version/pin | Platform | Source | License | Modifications | Upstream |
|---|---|---|---|---|---|---|
| FreeType | 2.15.0 | Both | Fetched | FreeType License or GPL-2.0 | No | [freetype/freetype](https://gitlab.freedesktop.org/freetype/freetype) |
| HarfBuzz | 15.2.0 | Both | Fetched | MIT-style | No | [harfbuzz/harfbuzz](https://github.com/harfbuzz/harfbuzz) |
| libjpeg-turbo | 3.2.1 | Both | Fetched | IJG, BSD-3-Clause, and Zlib (file-specific) | No | [libjpeg-turbo/libjpeg-turbo](https://github.com/libjpeg-turbo/libjpeg-turbo) |
| libpng | 1.6.59 | Both | Fetched | libpng-2.0 | No | [pnggroup/libpng](https://github.com/pnggroup/libpng) |
| libwebp | 1.4.0 | Both | Fetched | BSD-3-Clause | No | [webmproject/libwebp](https://chromium.googlesource.com/webm/libwebp) |
| SDL3 | 3.4.22 | Both | Fetched | Zlib | No | [libsdl-org/SDL](https://github.com/libsdl-org/SDL) |
| Zstandard | 1.5.6 | Both | Fetched | BSD-2-Clause or GPL-2.0 | No | [facebook/zstd](https://github.com/facebook/zstd) |
| FFmpeg | 7.1.5 | macOS | Fetched | LGPL-2.1-or-later; component/build terms vary | No | [FFmpeg/FFmpeg](https://github.com/FFmpeg/FFmpeg) |
| MoltenVK | 1.4.2 | macOS | Fetched | Apache-2.0 | No | [KhronosGroup/MoltenVK](https://github.com/KhronosGroup/MoltenVK) |
| Qt Base | 6.12.1 | Both | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | Yes | [qt/qtbase](https://github.com/qt/qtbase) |
| Qt Image Formats | 6.12.1 | Both | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | No | [qt/qtimageformats](https://github.com/qt/qtimageformats) |
| Qt SVG | 6.12.1 | Both | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | No | [qt/qtsvg](https://github.com/qt/qtsvg) |
| Qt Tools | 6.12.1 | Both | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | No | [qt/qttools](https://github.com/qt/qttools) |
| Qt Translations | 6.12.1 | Both | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | No | [qt/qttranslations](https://github.com/qt/qttranslations) |
| Qt Wayland | 6.12.1 | Linux | Fetched | [Module/file-specific](https://doc.qt.io/qt-6.12/licensing.html) (LGPL, GPL, or commercial) | No | [qt/qtwayland](https://github.com/qt/qtwayland) |
| libbacktrace | [`ad106d5`](https://github.com/ianlancetaylor/libbacktrace/commit/ad106d5fdd5d960bd33fae1c48a351af567fd075) | Linux | Fetched | BSD-3-Clause | No | [ianlancetaylor/libbacktrace](https://github.com/ianlancetaylor/libbacktrace) |
| cpuinfo | [`66ee79c`](https://github.com/pytorch/cpuinfo/commit/66ee79c038d70dad9f08705b2c9b3e58f6d8f512) | Both | Fetched | BSD-2-Clause | No | [pytorch/cpuinfo](https://github.com/pytorch/cpuinfo) |
| PlutoSVG | 0.0.8 | Both | Fetched | MIT | No | [sammycage/plutosvg](https://github.com/sammycage/plutosvg) |
| PlutoVG | 1.3.3 | Both | Fetched | MIT | No | [sammycage/plutovg](https://github.com/sammycage/plutovg) |
| shaderc | 2026.3 | Both | Fetched | Apache-2.0; synced dependencies have separate terms | No | [google/shaderc](https://github.com/google/shaderc) |
| SPIRV-Cross | `vulkan-sdk-1.3.290.0` | Both | Fetched (Git) | Apache-2.0 | No | [KhronosGroup/SPIRV-Cross](https://github.com/KhronosGroup/SPIRV-Cross) |

## Modification and pin notes

- **Yes** means a script applies a change to fetched third-party source. **No** means no such change is visible in these scripts; it does not prove the upstream archive or its transitive dependencies are unmodified. Build options and installation steps do not count as source modifications.
- Qt Base is patched on both platforms: macOS changes `macdeployqt` so it copies the SVG image-format plugin even without a direct QtSvg link; Linux applies [`qtbase-disable-pcre2-jit.patch`](../../../scripts/deps/qtbase-disable-pcre2-jit.patch).
- The macOS script fetches FFmpeg source and builds shared libraries; the Linux script does not fetch FFmpeg. The repository also vendors FFmpeg headers; see the [vendored inventory](vendored_dependencies.md).
- The scripts call shaderc's `utils/git-sync-deps` and MoltenVK's `fetchDependencies`. Those commands acquire further upstream sources whose pins are defined by the downloaded upstream trees, rather than directly in these scripts. They need a separate transitive-dependency audit for a full build bill of materials.
- PlutoVG 1.3.3 is a deliberate compatibility pin for PlutoSVG 0.0.8, as recorded in both scripts. The version and license columns summarize primary projects; packages with bundled code or mixed licenses need file-level review before distribution.
