#!/bin/bash
set -euo pipefail

. scripts/lib.sh

curl -fL https://www.libsdl.org/release/SDL2-devel-$SDL_VERSION-VC.zip -o SDL2.zip
7z x -y -bd SDL2.zip
mv SDL2-$SDL_VERSION SDL2_VC

if [ "$GH_CPU_ARCH" = "i386" ]; then
	rustup target add i686-pc-windows-msvc
fi

curl -L https://github.com/FWGS/potential-meme/releases/download/prebuilts/mingw-w64-x86_64-pkgconf-1.2.3.0-1-any.pkg.tar.zst -o pkgconf.tar.zst
7z x pkgconf.tar.zst
7z x pkgconf.tar
rm pkgconf.tar*
mv mingw64 pkgconf

# Pin the FFmpeg 7.1 build that matches avi_ffmpeg.h.
# The "latest" release now contains FFmpeg 9.0 and no longer publishes 7.1 assets.
FFMPEG_RELEASE=autobuild-2024-12-12-21-37
if [ "$GH_CPU_ARCH" = "i386" ]; then
	FFMPEG_ARCHIVE=ffmpeg-n7.1-58-g10aaf84f85-win32-lgpl-shared-minimal-7.1
else
	FFMPEG_ARCHIVE=ffmpeg-n7.1-58-g10aaf84f85-win64-lgpl-shared-minimal-7.1
fi
curl -fL https://github.com/FWGS/FFmpeg-Builds/releases/download/$FFMPEG_RELEASE/$FFMPEG_ARCHIVE.zip -o ffmpeg.zip
7z x -y -bd ffmpeg.zip
mv "$FFMPEG_ARCHIVE" ffmpeg
