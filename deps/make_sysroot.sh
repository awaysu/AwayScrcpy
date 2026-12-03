#!/usr/bin/env bash
# 用官方 scrcpy v4.0 Windows 版附帶的 DLL + 同版本原始碼的標頭檔，建立編譯用 sysroot
set -e
cd "$(dirname "$0")"
REL="${SCRCPY_RELEASE_DIR:?set SCRCPY_RELEASE_DIR to the official scrcpy-win64-v4.0 folder}"
SR="$PWD/sysroot"
rm -rf "$SR"; mkdir -p "$SR/include" "$SR/lib/pkgconfig" "$SR/bin" "$SR/tmp"

# --- sources (headers only are used) ---
fetch() { # <url> <archive> <extracted dir>
  [ -d "src/$3" ] && return 0
  mkdir -p dl src
  [ -f "dl/$2" ] || curl -fL -o "dl/$2" "$1"
  tar -xf "dl/$2" -C src
}
fetch https://ffmpeg.org/releases/ffmpeg-8.1.1.tar.xz ffmpeg.tar.xz ffmpeg-8.1.1
fetch https://github.com/libsdl-org/SDL/archive/refs/tags/release-3.4.8.tar.gz sdl.tar.gz SDL-release-3.4.8
fetch https://github.com/libusb/libusb/archive/refs/tags/v1.0.29.tar.gz libusb.tar.gz libusb-1.0.29

# --- headers ---
FF=src/ffmpeg-8.1.1
for l in libavcodec libavformat libavutil libswresample; do
  mkdir -p "$SR/include/$l"; cp "$FF/$l"/*.h "$SR/include/$l/"
done
cat > "$SR/include/libavutil/avconfig.h" <<'H'
#ifndef AVUTIL_AVCONFIG_H
#define AVUTIL_AVCONFIG_H
#define AV_HAVE_BIGENDIAN 0
#define AV_HAVE_FAST_UNALIGNED 1
#endif
H
cp -r src/SDL-release-3.4.8/include/SDL3 "$SR/include/"
mkdir -p "$SR/include/libusb-1.0"; cp src/libusb-1.0.29/libusb/libusb.h "$SR/include/libusb-1.0/"

# --- import libraries from release DLLs ---
implib() { # <dll> <libname>
  cp "$REL/$1" "$SR/bin/"
  (cd "$SR/tmp" && gendef "$SR/bin/$1" >/dev/null 2>&1)
  dlltool -d "$SR/tmp/${1%.dll}.def" -D "$1" -l "$SR/lib/lib$2.dll.a"
}
implib avcodec-62.dll avcodec
implib avformat-62.dll avformat
implib avutil-60.dll avutil
implib swresample-6.dll swresample
implib SDL3.dll SDL3
implib libusb-1.0.dll usb-1.0

# --- pkg-config ---
pc() { # <name> <version> <lib> [cflags-subdir]
  cat > "$SR/lib/pkgconfig/$1.pc" <<P
prefix=$(cygpath -m "$SR")
Name: $1
Description: $1 (from official scrcpy release)
Version: $2
Libs: -L\${prefix}/lib -l$3
Cflags: -I\${prefix}/include$4
P
}
pc libavcodec 62.28.101 avcodec
pc libavformat 62.12.101 avformat
pc libavutil 60.26.101 avutil
pc libswresample 6.3.101 swresample
pc sdl3 3.4.8 SDL3
pc libusb-1.0 1.0.29 usb-1.0 /libusb-1.0
rm -rf "$SR/tmp"
echo "sysroot ready: $SR"
