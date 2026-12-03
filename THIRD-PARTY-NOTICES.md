# Third-party notices

AwayScrcpy is a modified build of **scrcpy** and redistributes the runtime
files of the official scrcpy v4.0 Windows release unchanged.

| Component | Files | License | Source |
|---|---|---|---|
| scrcpy 4.0 (modified: built-in toolbar) | `scrcpy.exe`, `scrcpy-server`, `scrcpy-noconsole.vbs`, `*.png` | Apache License 2.0 — Copyright (C) 2018 Genymobile, Copyright (C) 2018-2026 Romain Vimont | https://github.com/Genymobile/scrcpy |
| FFmpeg 8.1.1 | `avcodec-62.dll`, `avformat-62.dll`, `avutil-60.dll`, `swresample-6.dll` | LGPL v2.1 or later | https://ffmpeg.org |
| SDL 3.4.8 | `SDL3.dll` | zlib License | https://github.com/libsdl-org/SDL |
| libusb 1.0.29 | `libusb-1.0.dll` | LGPL v2.1 or later | https://github.com/libusb/libusb |
| Android Debug Bridge (platform-tools) | `adb.exe`, `AdbWinApi.dll`, `AdbWinUsbApi.dll` | Apache License 2.0 — Copyright (C) The Android Open Source Project | https://developer.android.com/tools/releases/platform-tools |

The FFmpeg, SDL and libusb libraries are dynamically linked and shipped as
separate DLLs exactly as built by the scrcpy project; they can be replaced by
compatible builds. Their source code is available from the links above, and the
build recipes used for these binaries are in the scrcpy repository
(`app/deps/`).

The changes made to scrcpy by AwayScrcpy are published in
`patches/awayscrcpy-toolbar.patch` at https://github.com/awaysu/AwayScrcpy.

AwayScrcpy is not affiliated with or endorsed by Genymobile or the scrcpy
project.
