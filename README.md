<div align="center">
  <img src="Assets/app_icon.png" alt="ThumbForge Icon" width="96" height="96" />
  <h1>ThumbForge</h1>
  <p><strong>Native Windows Shell Thumbnail Provider &amp; Preview Manager.</strong></p>
  <p>Built in C++17 and Flutter. Zero admin privileges required, zero default-app conflicts, and instant Explorer previews.</p>

  <p>
    <img src="https://img.shields.io/badge/release-v1.0.0-7C4DFF?style=flat-square" alt="Release v1.0.0" />
    <img src="https://img.shields.io/badge/platform-Windows%20x64-1E293B?style=flat-square" alt="Platform Windows x64" />
    <img src="https://img.shields.io/badge/license-MIT-059669?style=flat-square" alt="MIT License" />
    <img src="https://img.shields.io/badge/engine-C%2B%2B17%20%2B%20Flutter-4F46E5?style=flat-square" alt="Engine" />
  </p>

  <p>
    <a href="#why-thumbforge">Why ThumbForge</a> &middot;
    <a href="#supported-formats">Supported Formats</a> &middot;
    <a href="#installation">Installation</a> &middot;
    <a href="#build-from-source">Build from Source</a>
  </p>

  <img src="Assets/screenshot.jpg" alt="ThumbForge Application Screenshot" width="840" />
</div>

---

## Why ThumbForge

Windows File Explorer lacks built-in thumbnails for many developer, media, and e-book formats—or relies on slow, inconsistent handlers that break when default apps change.

ThumbForge registers isolated per-user `IThumbnailProvider` COM handlers under `HKEY_CURRENT_USER\Software\Classes`, keeping your default file associations 100% untouched while rendering crisp, native thumbnails directly inside File Explorer.

- **Non-Invasive Registry Isolation:** Backs up existing per-extension thumbnail handlers under `HKCU\Software\ThumbForge\Backup` and restores them cleanly on reset or uninstall.
- **No Admin Elevation Required:** Installs and registers per-user without UAC prompts.
- **Built-In Live Preview Lab:** Test any preset or local file inside the AMOLED Liquid Glass desktop app before applying changes to Windows Explorer.
- **Automatic Cache Purge:** Automatically notifies Windows Shell and clears stale `thumbcache_*.db` entries when applying or resetting providers.

---

## Supported Formats

| Provider | Extensions | Rendering Engine |
| --- | --- | --- |
| **PDF** | `.pdf` | PDFium (full-height Page 1, centered lock &amp; corrupt indicators) |
| **Video** | `.mp4`, `.mkv`, `.avi`, `.mov`, `.webm`, `.wmv`, `.flv`, `.m4v`, `.ts`, `.3gp` | FFmpeg (preserves 16:9, 9:16, 1:1 with play overlay) |
| **Audio** | `.mp3`, `.flac`, `.wav`, `.m4a`, `.aac`, `.ogg`, `.wma`, `.opus` | FFmpeg + GDI+ (album art or transparent vinyl disc) |
| **APK** | `.apk` | Native ZIP/AXML parser (extracts Android launcher icon) |
| **Code &amp; Markup** | `.json`, `.md`, `.js`, `.ts`, `.tsx`, `.css`, `.py`, `.cpp`, `.dart`, `.sql`, `.yaml`, and 30+ more | Native GDI+ (A4 light syntax sheets + white A4 Markdown pages) |
| **HTML** | `.html`, `.htm` | Headless Chromium / Edge (true A4 page screenshot) |
| **EPUB** | `.epub` | Native ZIP/OPF + Chromium/GDI+ (cover art or Chapter 1 preview) |
| **HEIC** | `.heic`, `.heif` | FFmpeg + GDI+ (full aspect ratio photo decoding) |

---

## Installation

1. Download the latest `ThumbForge-Setup-x64.exe` from the [Releases](https://github.com/mahtab-jack/ThumbForge/releases) page (or `dist/ThumbForge-Setup-x64.exe`).
2. Run the installer—no administrator privileges required.
3. Launch **ThumbForge**, toggle your preferred providers, and click **APPLY THUMBNAILS**.

---

## Build from Source

### Prerequisites
- Windows 10 / 11 (x64)
- Visual Studio 2022 / 2026 with **Desktop development with C++** (MSVC, Windows SDK, CMake)
- [Flutter SDK](https://flutter.dev/) (Windows desktop enabled)
- Optional: [FFmpeg](https://ffmpeg.org/) (`C:\ffmpeg\bin\ffmpeg.exe`) for Video, Audio, and HEIC decoding, and [Inno Setup 7](https://jrsoftware.org/isinfo.php) to build the installer

### 1. Build Native C++ Shell Extension &amp; CLI
```bat
cd native
build.bat
```
Copy `ThumbForgeProvider.dll`, `ThumbForgeCli.exe`, and `pdfium.dll` from `native\build_nmake\` into `build\windows\x64\runner\Release\` (and `windows\runner\` if needed).

### 2. Build Flutter Desktop App
```bat
flutter pub get
flutter build windows --release --no-tree-shake-icons
```

### 3. Build Installer (Optional)
```bat
"C:\Program Files\Inno Setup 7\ISCC.exe" installer.iss
```

---

## License

This project is open-sourced under the [MIT License](LICENSE).
