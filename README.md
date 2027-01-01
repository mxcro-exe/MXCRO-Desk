<div align="center">

<img src="assets/icons/mxcro_app_icon.svg" width="88" height="88" alt="MXCRO Desk Logo" />

# MXCRO Desk

**Offline-First Apple-Style Notes, NLP Tasks, Smart Alarms, Pinned Desktop Glass Widgets, Screen Capture & Vibe-Coder Productivity Suite**  
Built from **one shared Flutter + Riverpod 3.x codebase** for **Windows (`EXE`)** & **Android (`APK`)** — zero third-party plugin bloat, zero cloud lock-in.

[![Flutter](https://img.shields.io/badge/Flutter-3.50%2B%20Impeller-0A84FF?style=flat-square&logo=flutter)](https://flutter.dev)
[![CI](https://img.shields.io/github/actions/workflow/status/mxcro-exe/MXCRO-Desk/ci.yml?branch=main&style=flat-square&label=CI%20Tests)](https://github.com/mxcro-exe/MXCRO-Desk/actions)
[![State](https://img.shields.io/badge/Riverpod-3.x%20Notifiers-10B981?style=flat-square)](https://riverpod.dev)
[![Database](https://img.shields.io/badge/Drift%20SQLite-WAL%20%2B%20FTS5-F59E0B?style=flat-square&logo=sqlite)](https://drift.simonbinder.eu)
[![Platforms](https://img.shields.io/badge/Platforms-Windows%20EXE%20%7C%20Android%20APK-6366F1?style=flat-square)](#quick-start--build)
[![Languages](https://img.shields.io/badge/Bilingual-English%20%2B%20%E0%AE%A4%E0%AE%AE%E0%AE%BF%E0%AE%B4%E0%AF%8D-EC4899?style=flat-square)](#design-system--bilingual-typography)
[![License](https://img.shields.io/badge/License-MIT-94A3B8?style=flat-square)](LICENSE)

</div>

---

## Why MXCRO Desk?

Most productivity apps force you to choose between bloated Electron wrappers (300–600 MB RAM) or fragmented single-platform utilities that require paid subscriptions to sync between laptop and phone.

**MXCRO Desk** combines **macOS Sequoia / iOS 18 physical-glass craft** with **bare-metal Win32 C++ & Kotlin native channels**—giving you desktop sticky glass widgets, instant FTS5 knowledge search, unmissable local alarms, developer tools, and peer-to-peer Wi-Fi sync in one fast binary.

```mermaid
flowchart LR
    UI["Apple Glass UI (Impeller · Dynamic Island · Squircle Bezels)"] --> REG["Zero-Load ModuleRegistryController"]
    REG -->|"OFF = Unload Sockets/Hotkeys/Timers"| IDLE["0% Idle CPU"]
    UI --> DB["Drift SQLite Isolate (WAL + FTS5 Unicode61 EN/TA)"]
    UI --> WIN["Windows C++ Host (Tray · Hotkeys · Layered Widgets · GDI · MCI Audio · OCR)"]
    UI --> AND["Android Kotlin Host (AlarmManager · BootReceiver · BiometricPrompt · MediaRecorder)"]
    DB <-->|"Zero-Internet UDP 47473 + WebSocket LWW"| LAN["PC <-> Phone LAN Sync + Ring Peer"]
    DB <-->|"Offline Outbox + RLS"| SUPA["Optional Supabase Free Tier"]
```

---

## Core Modules (100% Toggleable — "Zero-Load Off-Switch")

Open **Modules** inside the app and toggle any module **ON / OFF** or apply a 1-click preset (**Lite Mode**, **Focus Mode**, **Vibe-Coder Pro Mode**). Disabled subsystems immediately unregister global Win32 hotkeys, close listening sockets, stop timers, and persist preferences locally.

| Module | What It Does | Windows Native Hook | Android Native Hook |
| :--- | :--- | :--- | :--- |
| **Pinned Desktop Glass Widgets** | Pin any Note or tickable Task directly onto your desktop with **16px magnetic edge-snapping**, **`DRAG` / `LOCK`** toggle, and **Desktop Layer** vs **Always-On-Top** modes | Win32 Layered HWNDs (`WS_EX_LAYERED`, `HWND_TOPMOST` / `HWND_BOTTOM`) | Registry Preview & Sync |
| **Rich Notes & Knowledge Graph** | Hybrid Markdown editor with `/` slash blocks, `[[Wiki-Links]]`, Backlinks panel, interactive Knowledge Graph canvas, **Q:/A: Flashcards**, **Browser-Style Tabs**, **Split-Screen Dual Editor**, **Time Machine Versions**, and Self-Destruct timers | Background Drift Isolate + FTS5 | Background Drift Isolate + FTS5 |
| **NLP Tasks & Smart Alarms** | Type `"Check XAU/USD tomorrow 12 pm !high #trading"` or `"Pay rent every month on 5th at 9am"` -> offline parser extracts date, time, priority, recurrence & schedules local alarms with **6 chimes**, custom audio picker, drag reorder, and **Math / Shake / Phrase Anti-Snooze** | `winmm.dll` `PlaySoundW` + Tray Toasts + `schtasks` fallback | `AlarmManager` Exact Alarms + `BOOT_COMPLETED` + `JobScheduler` + OEM Battery Wizard |
| **Screen Snipper, Annotator & Lazy OCR** | Multi-monitor virtual capture, crosshair + live `W × H` marquee scaling, zero-click `CF_DIB` clipboard copy, Pen / Highlight / Redact, **Frame Burst**, **Vector `.svg` export**, and **on-demand OCR** (EN + installed languages) | Win32 `BitBlt` + `Windows.Media.Ocr` (disposes immediately) | Offline URL & HEX Extractor |
| **Global Hotkeys, Tray, Clipboard & Eyedropper** | System-wide hotkeys that wake from tray, Spotlight FTS5 Search (`Alt + Space`), Pixel `#HEX` Eyedropper, Pin Active Window On-Top, Clipboard Ring (`WM_CLIPBOARDUPDATE`), and **interactive Key-Recorder** with conflict detector | `RegisterHotKey`, `Shell_NotifyIconW`, `SetProcessWorkingSetSize`, `SetThreadExecutionState` | In-app Spotlight & Clipboard |
| **Vibe-Coder Pro Studio** | AI **Prompt Vault** (`{{variable}}` compiler), offline **JSON Formatter/Minifier**, **JWT Decoder**, live **Regex Matcher**, text snippets, animated **Dynamic Island Pomodoro**, Windows **Caffeine** keep-awake, and keyed stream-cipher **`.env` Secrets Vault** | Hardware Caffeine + Instant Clipboard | Full Dev Studio |
| **Voice Memos Studio** | Live waveform recorder, playback, and 1-tap **To Note** Markdown export — dormant at **0% CPU** until enabled | Win32 MCI `.wav` + `PlaySoundW` | Android `MediaRecorder` `.m4a` + `MediaPlayer` |
| **Security & Panic Decoy Vault** | Lock workspace via PIN or biometric sensor, customize **Primary PIN** & **Panic Decoy PIN** in Settings -> entering the Panic PIN opens a clean decoy workspace that hides `.env` secrets completely | Custom Primary / Panic PIN Overlay | `android.hardware.biometrics.BiometricPrompt` + PIN |
| **PC <-> Phone LAN Sync & Cloud Backup** | **Zero-internet Wi-Fi sync** via UDP auto-discovery (`47473`) + WebSocket LWW merge, **Ring Peer** chime, **Universal Clipboard Push**, **Supabase Free Tier** delta sync (`SyncOutbox` + HTTP `540`/`503` auto-pause detection), and **`.json` + Markdown `.md` Backup / Lossless Restore** | `dart:io` `HttpServer` / `RawDatagramSocket` | `ACCESS_WIFI_STATE` / `CHANGE_WIFI_MULTICAST_STATE` |

---

## Default Windows Global Hotkeys

All shortcuts are rebindable in **Modules -> Global System Hotkeys** with live collision checks and automatically unregister when their owning module is switched OFF:

| Action | Default Shortcut | Action | Default Shortcut |
| :--- | :--- | :--- | :--- |
| **Quick Note (Spotlight)** | `Ctrl + Alt + N` | **Clipboard History Ring** | `Ctrl + Alt + V` |
| **Quick Reminder (NLP)** | `Ctrl + Alt + R` | **Pixel Eyedropper (`#HEX`)** | `Ctrl + Alt + C` |
| **Mini Sticky Scratchpad** | `Ctrl + Alt + T` | **Pin Active Window On-Top** | `Ctrl + Alt + P` |
| **Global FTS5 Search Palette** | `Alt + Space` | **AI Prompt Vault** | `Ctrl + Alt + I` |
| **Instant Screen Snip** | `Ctrl + Shift + S` *(plus 1-click `PrtSc Settings` helper)* | | |

---

## Design System & Bilingual Typography

- **Palette:** Titanium Dark (`#0A0A0D` canvas, `#13141A` elevated) and Alabaster Light (`#F6F6F8` canvas), locked to **Apple Electric Cobalt (`#0A84FF`)** with Double-Bezel squircles (`RoundedSuperellipseBorder`), subtle top-edge specular rim highlights, cursor-tracking radial hover glow, Dynamic Island pill morphs, and spring-animated **Signature Checkbox Celebrations**.
- **Bilingual Offline Fonts:** Bundled `Plus Jakarta Sans`, `Noto Sans Tamil` (`height >= 1.5` to prevent Tamil vowel diacritic clipping), and `JetBrains Mono` (`tabularFigures` for timers & dimensions). Toggle between **English** and **தமிழ்** anytime.

---

## Architecture & Engineering Choices

MXCRO Desk deliberately avoids heavyweight Flutter C++/Gradle plugin wrappers where direct platform channels shine:
1. **Zero Plugin Symlink Pain on Windows:** Works out-of-the-box even when Windows **Developer Mode** is disabled—native functionality lives directly in `windows/runner/mxcro_native_host.cpp` and `android/app/src/main/kotlin/.../MainActivity.kt`.
2. **Database Isolation:** Drift runs on a dedicated **background Isolate** in `WAL` mode with an **FTS5 `unicode61`** virtual index supporting both English and Tamil scripts without UI frame drops (`sqlite3.dll` 3.54.1 bundled on Windows, `sqlite3-native-library:3.52.0` on Android).
3. **Persistence Without Bloat:** Theme, Language, Module Toggles, Rebound Hotkeys, and Custom Vault/Panic PINs persist cleanly in `%LOCALAPPDATA%/MxcroDesk/mxcro_prefs.json`.
4. **Engineering Candor:**
   - Windows Impeller allocates a D3D11 swapchain while windowed (~145 MB active Working Set measured); **Tray Mode** hides the main HWND and calls `SetProcessWorkingSetSize(-1, -1)` to trim working set pages while keeping global hotkeys alive.
   - Windows 11 reserves `PrintScreen` (`PrtSc`) at the OS shell layer unless disabled under Accessibility -> Keyboard; `Ctrl + Shift + S` works out-of-the-box alongside the 1-click `PrtSc Settings` deep link.
   - Supabase Free Tier projects auto-pause after 7 days of inactivity; MXCRO Desk keeps edits queued in `SyncOutbox` and surfaces clear HTTP `540`/`503` resume prompts instead of losing data.

---

## Quick Start & Build

### Prerequisites
- **Flutter SDK** (`3.14`+ Dart / Flutter stable with Windows & Android toolchains)
- **Windows Builds:** Visual Studio Build Tools / Community (C++ Desktop workload + CMake)
- **Android Builds:** Android SDK + NDK `28.2.13676358`

### Run Full Verification + Build Windows EXE & Android APK

```powershell
# Clone repository
git clone https://github.com/mxcro-exe/MXCRO-Desk.git
cd MXCRO-Desk

# Install Dart dependencies
flutter pub get

# Run static architecture guardrails, analyzer, 40+ unit/widget tests,
# and build both Windows Release EXE + Android Debug APK
powershell -ExecutionPolicy Bypass -File .\scripts\verify_stage.ps1 -Stage 7 -BuildWindows -BuildAndroid
```

### Launch & Install Built Binaries

```powershell
# Run Windows Desktop Release EXE (keep alongside sqlite3.dll & data/ folder)
Start-Process .\build\windows\x64\runner\Release\mxcro_desk.exe

# Install Android APK via USB Debugging (ADB)
adb install -r .\build\app\outputs\flutter-apk\app-debug.apk

# Or build compact split-per-ABI Android Release APKs
flutter build apk --release --split-per-abi
```

### Optional: 30-Second Supabase Free-Tier Cloud Sync Setup
1. Create a free project on [Supabase](https://supabase.com).
2. Open **SQL Editor** -> paste and run [`docs/supabase_schema.sql`](docs/supabase_schema.sql) to create `public.sync_deltas` with Row-Level Security (`RLS`).
3. Inside **MXCRO Desk -> Modules**, turn **Cloud Delta Sync** ON, open **Sync & Backup**, and enter your **Project URL** & **Anon Key**.

---

## Repository Layout

```text
├── android/app/src/main/kotlin/.../MainActivity.kt   # AlarmManager, BootReceiver, BiometricPrompt, MediaRecorder
├── assets/                                           # Bundled WAV chimes, fonts (Sans/Tamil/Mono), SVG/ICO icons
├── docs/
│   ├── ARCHITECTURE.md                               # Resource budgets, module architecture, OS limits
│   └── supabase_schema.sql                           # Postgres sync_deltas table + RLS policies
├── lib/
│   ├── core/                                         # Theme, Motion, Dynamic Island, L10n, NLP, Alarms, Hotkeys, Prefs
│   ├── data/                                         # Drift SQLite isolate schema v3 + FTS5 + DAOs + Repositories
│   └── features/                                     # Notes, Tasks, Alarms, Desktop Widgets, Snipper, Vibe-Coder, Vault, Sync
├── scripts/verify_stage.ps1                          # Portable automated test & multi-platform build runner
├── test/                                             # Stages 1-7 automated unit, loopback WebSocket, HTTP & widget suites
└── windows/runner/mxcro_native_host.cpp              # Win32 Tray, Hotkeys, Glass Widgets, GDI Capture, MCI Voice, Telemetry
```

---

## License

Released under the [MIT License](LICENSE). Built for fast, private, offline-first work across Windows and Android.
