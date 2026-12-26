#!/bin/bash
set -euo pipefail

. scripts/lib.sh

# GitHub's Windows runners provide 7-Zip, but not the Info-ZIP `unzip`
# utility. Use 7-Zip consistently for all ZIP archives.
if ! command -v 7z >/dev/null 2>&1; then
	echo "7-Zip is required to extract Windows build dependencies" >&2
	exit 1
fi

extract_zip() {
	local archive="$1"
	7z x -y -bd -bso0 -bsp0 "$archive"
}

curl --fail --location --retry 3 "https://libsdl.org/release/SDL2-devel-$SDL_VERSION-VC.zip" -o SDL2.zip
extract_zip SDL2.zip
if [ ! -d "SDL2-$SDL_VERSION" ]; then
	echo "SDL2 archive did not contain the expected directory: SDL2-$SDL_VERSION" >&2
	exit 1
fi
mv "SDL2-$SDL_VERSION" SDL2_VC

if [ "$GH_CPU_ARCH" = "i386" ]; then
	rustup target add i686-pc-windows-msvc
fi

curl --fail --location --retry 3 https://github.com/FWGS/potential-meme/releases/download/prebuilts/mingw-w64-x86_64-pkgconf-1.2.3.0-1-any.pkg.tar.zst -o pkgconf.tar.zst
7z x -y pkgconf.tar.zst
7z x -y pkgconf.tar
rm -f pkgconf.tar.zst pkgconf.tar
if [ ! -d mingw64 ]; then
	echo "pkgconf archive did not contain the expected mingw64 directory" >&2
	exit 1
fi
mv mingw64 pkgconf

FFMPEG_ARCHIVE="$(get_ffmpeg_archive)"
curl --fail --location --retry 3 "https://github.com/FWGS/FFmpeg-Builds/releases/download/latest/$FFMPEG_ARCHIVE.zip" -o ffmpeg.zip
extract_zip ffmpeg.zip
if [ ! -d "$FFMPEG_ARCHIVE" ]; then
	echo "FFmpeg archive did not contain the expected directory: $FFMPEG_ARCHIVE" >&2
	exit 1
fi
mv "$FFMPEG_ARCHIVE" ffmpeg
