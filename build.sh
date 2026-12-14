#!/usr/bin/env bash
# Build AwayScrcpy (scrcpy v4.0 + toolbar patch) for Windows x64 -> dist/
# Run from Git Bash. Needs: gcc (MinGW-w64 UCRT), meson, ninja, pkgconf, and
# the official scrcpy-win64-v4.0 release (runtime DLLs, adb, scrcpy-server).
set -e
cd "$(dirname "$0")"
ROOT="$(pwd -W)"
REL="${SCRCPY_RELEASE_DIR:-$(cygpath -u "$LOCALAPPDATA")/Microsoft/WinGet/Packages/Genymobile.scrcpy_Microsoft.Winget.Source_8wekyb3d8bbwe/scrcpy-win64-v4.0}"
if [ ! -d "$REL" ]; then
  echo "Official scrcpy-win64-v4.0 folder not found." >&2
  echo "Install it (winget install Genymobile.scrcpy) or set SCRCPY_RELEASE_DIR." >&2
  exit 1
fi

# scrcpy v4.0 source + AwayScrcpy patch
if [ ! -d scrcpy ]; then
  git clone --depth 1 --branch v4.0 https://github.com/Genymobile/scrcpy.git scrcpy
  git -C scrcpy apply --whitespace=nowarn ../patches/awayscrcpy-toolbar.patch
fi

# program icon (exe resource; the window icon is dist/scrcpy.png below)
cp assets/icon.ico scrcpy/app/data/icon.ico

[ -d deps/sysroot ] || SCRCPY_RELEASE_DIR="$REL" bash deps/make_sysroot.sh
export PKG_CONFIG=pkgconf
export PKG_CONFIG_LIBDIR="$ROOT/deps/sysroot/lib/pkgconfig"
unset PKG_CONFIG_PATH
MESON=meson
[ -x .venv/Scripts/meson ] && MESON=.venv/Scripts/meson
if [ ! -d build ]; then
  "$MESON" setup build scrcpy --buildtype=release --strip \
    -Dcompile_server=false -Dportable=true
fi
ninja -C build

rm -rf dist; mkdir -p dist
cp build/app/scrcpy.exe dist/
cp "$REL"/*.dll "$REL"/adb.exe "$REL"/scrcpy-server "$REL"/*.png "$REL"/scrcpy-noconsole.vbs dist/
cp assets/icon.png dist/scrcpy.png
cp LICENSE dist/LICENSE.txt
cp THIRD-PARTY-NOTICES.md dist/THIRD-PARTY-NOTICES.txt
echo "OK -> $ROOT/dist/scrcpy.exe"
