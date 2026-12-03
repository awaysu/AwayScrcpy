# AwayScrcpy

Android 螢幕投影與控制工具（Windows）。以 [scrcpy](https://github.com/Genymobile/scrcpy) 4.0 為基礎，在投影視窗底部加上一列工具列，截圖、錄影、切換聲音輸出不必再開命令列。

*An Android screen mirroring tool for Windows: [scrcpy](https://github.com/Genymobile/scrcpy) 4.0 with a toolbar at the bottom of the mirror window for screenshots, recording and audio output switching. English notes are at the bottom.*

## 功能

- **Screenshot**：把手機目前畫面存成 PNG（原始解析度）。
- **Record**：開始／停止錄影，存成 MP4（一律含聲音），按鈕上顯示已錄時間。
- **Save Folder**：選擇存檔資料夾，預設是「圖片\AwayScrcpy」。
- **Open Folder**：在檔案總管開啟存檔資料夾（點按鈕上方的路徑文字也可以）。
- **Audio: Device／PC**：切換聲音由裝置播放（預設）或轉到電腦播放，設定會記住。錄影中無法切換。
- 視窗較窄時按鈕會改用短標籤（Shot、Rec、Set Dir、Open Dir、Snd）。
- 其餘操作（滑鼠鍵盤控制、快速鍵、命令列參數）與原版 scrcpy 4.0 相同，唯一差別是投影視窗本身不播放聲音，改由 Audio 按鈕控制。

聲音在裝置上播放時錄影：Android 13 以上裝置會繼續出聲，同時錄進影片（少數禁止擷取音訊的 App 錄不到）；Android 11、12 錄影期間裝置會暫時靜音，停止後恢復。

## 下載

- 網站：https://www.awaysu.cc/software/awayscrcpy
- GitHub：[Releases](https://github.com/awaysu/AwayScrcpy/releases)

| 檔案 | 說明 |
|---|---|
| `AwayScrcpy-Setup-x.y.z.exe` | 安裝版，不需系統管理員權限 |
| `AwayScrcpy-x.y.z-windows-portable.zip` | 免安裝版，解壓縮後執行 `scrcpy-noconsole.vbs`（或 `scrcpy.exe`） |

安裝檔已內含 adb，不需另外安裝 scrcpy 或 Android SDK。

## 使用

1. 手機開啟「開發人員選項 → USB 偵錯」，用 USB 線接上電腦，並在手機上允許偵錯。
2. 執行 AwayScrcpy，投影視窗就會出現，工具列在視窗最下方。

需求：Windows 10／11（64 位元）、Android 5.0 以上。

## 自行編譯

在 Git Bash 執行，需要 MinGW-w64（UCRT）gcc、meson、ninja、pkgconf，以及官方 scrcpy v4.0 Windows 版（`winget install Genymobile.scrcpy`，或用 `SCRCPY_RELEASE_DIR` 指定資料夾）。

```bash
bash build.sh        # 下載 scrcpy v4.0 原始碼、套用 patches/、編譯，輸出到 dist/
ISCC.exe installer.iss   # 用 Inno Setup 6 產生 installer/AwayScrcpy-Setup-x.y.z.exe
```

對 scrcpy 的全部修改都在 [`patches/awayscrcpy-toolbar.patch`](patches/awayscrcpy-toolbar.patch)。執行檔連結的是官方版附帶的 FFmpeg／SDL／libusb DLL，`deps/make_sysroot.sh` 會用這些 DLL 和對應版本的標頭檔建立編譯環境。

## English

- **Screenshot** saves the current device screen as a PNG, **Record** starts/stops an MP4 recording, **Save Folder** chooses where files go (default: `Pictures\AwayScrcpy`), **Open Folder** opens it, **Audio: Device/PC** switches between the device playing its own sound (default) and forwarding it to the computer.
- Recordings always include audio. With audio on the device, Android 13+ keeps playing while recording; Android 11/12 is muted until the recording stops.
- Everything else behaves like upstream scrcpy 4.0, including shortcuts and command-line options, except that the mirror window itself does not play audio.
- Enable USB debugging on the device, connect it over USB, then start AwayScrcpy. adb is bundled.
- Requirements: Windows 10/11 x64, Android 5.0+.

## 授權 / License

Apache License 2.0，與 scrcpy 相同，見 [LICENSE](LICENSE)。隨附的第三方元件見 [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)。

scrcpy is Copyright (C) 2018 Genymobile and Copyright (C) 2018-2026 Romain Vimont. AwayScrcpy is an independent modification and is not affiliated with or endorsed by Genymobile or the scrcpy project.
