<div align="center">

<img src="./assets/live-banner.svg" alt="MXCRO Desk Animated Titanium Hero" width="100%"/>

<br/>

[![Release Zip](https://img.shields.io/badge/RELEASE_ZIP-933_MB-0A84FF?style=for-the-badge&logo=github)](https://github.com/mxcro-exe/MXCRO-Desk/releases/tag/v1.0-release)
[![Flutter](https://img.shields.io/badge/Flutter-3.50%2B_Impeller-38BDF8?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-3.x-10B981?style=for-the-badge)](https://riverpod.dev)
[![SQLite](https://img.shields.io/badge/Drift_SQLite-WAL_%2B_FTS5-F59E0B?style=for-the-badge&logo=sqlite&logoColor=white)](https://drift.simonbinder.eu)
![Bilingual](https://img.shields.io/badge/UI-English_%2B_%E0%AE%A4%E0%AE%AE%E0%AE%BF%E0%AE%B4%E0%AF%8D-EC4899?style=for-the-badge)

<br/>

**[Modules](#zero-load-module-matrix) · [Design System](#titanium-design-system--typography) · [Build & Run](#windows--android-build-guide) · [Directory Map](#codebase-map) · [Download Package](#release-package-download)**

[![Author](https://img.shields.io/badge/BUILT_BY-mxcro--exe-0F172A?style=for-the-badge&logo=github)](https://github.com/mxcro-exe)
[![License](https://img.shields.io/badge/LICENSE-PROPRIETARY_%C2%A9_mxcro-EF4444?style=for-the-badge)](./LICENSE)

</div>

---

## Crafted Like Native Titanium — Built for Zero Bloat

Most desktop productivity suites ship bloated Electron wrappers (300–600 MB RAM) or lock your phone-to-PC sync behind paid subscriptions. **MXCRO Desk** runs from **one shared Flutter + Riverpod 3.x codebase** wired straight into **Win32 C++** on Windows and **Kotlin** on Android — delivering pinned desktop glass widgets, instant FTS5 full-text search, unmissable local alarms, developer utilities, and peer-to-peer Wi-Fi sync.

<div align="center">
<img src="./assets/showcase.svg" alt="MXCRO Desk Zero-Load Module Switchboard" width="100%"/>
</div>

---

## Zero-Load Module Matrix

Open **Modules** inside the app to switch any feature **ON / OFF** or activate a 1-click preset profile (**Lite Mode**, **Focus / Work Mode**, **Vibe-Coder Pro Mode**). Disabling a module cleanly unregisters global Win32 hotkeys, closes listening sockets, cancels timers, and persists your selection locally.

| Module | Capabilities & Workflow | Windows C++ Native Hook | Android Kotlin Native Hook |
| :--- | :--- | :--- | :--- |
| **Pinned Desktop Glass Widgets** | Pin any Note or tickable Task onto your desktop with `16px` magnetic edge-snapping, `DRAG` / `LOCK` toggle, and **Desktop Layer** vs **Always-On-Top** modes | Layered `HWND` (`WS_EX_LAYERED`, `HWND_TOPMOST` / `HWND_BOTTOM`) | Registry Preview & Sync |
| **Rich Notes & Knowledge Graph** | Hybrid Markdown editor, `/` slash blocks, `[[Wiki-Links]]`, Backlinks panel, interactive Graph canvas, Flashcards & Time Machine revisions | Dedicated Drift SQLite background Isolate | Shared Drift Isolate |
| **NLP Tasks & Smart Alarms** | Offline natural-language task parsing, repeating schedules, anti-snooze challenges & 7 custom `.wav` chimes | `MCI` Audio Engine + Tray notifications | `AlarmManager` + `BootReceiver` |
| **Screen Capture, OCR & QR** | `PrtSc` snipping overlay, auto-clipboard, annotations, lazy OCR/QR extraction, screen-to-GIF & color eyedropper | Native `GDI` capture + OCR bridge | Quick gallery / share import |
| **Vibe-Coder Suite** | AI Prompt Vault with `{{variables}}`, JSON/JWT/Regex workbench, local `.env` vault, text expander & Pomodoro timer | Global hotkey expander | Mobile vault & viewer |
| **Encrypted Vault** | PIN / Biometric / Windows Hello lock with **Decoy Panic PIN** support | Windows Hello prompt | `BiometricPrompt` + `MediaRecorder` |
| **Zero-Internet LAN Sync** | Direct PC ↔ Phone peer sync using **UDP `47473` discovery + WebSocket LWW** conflict resolution (plus optional Supabase offline outbox with RLS) | Local UDP/WS socket host | Peer listener |

---

## Titanium Design System & Typography

- **OLED Dark & Apple Light Surfaces:** Dark `#0A0A0D` / `#13141A` / `#0F1015` · Light `#F6F6F8` / `#FFFFFF` / `#ECEEF2` · Accent lock: Electric Cobalt `#0A84FF` (`#4DA3FF` highlight).
- **Double-Bezel Squircles & Dynamic Island:** `RoundedSuperellipseBorder`, spring physics (`SpringSimulation`), Dynamic Island live activity pill, and iridescent borders.
- **Bundled Offline Fonts (`assets/fonts/`):** `Plus Jakarta Sans` (UI display), **`Noto Sans Tamil`** (`height >= 1.5` so Tamil vowel diacritics never clip), and `JetBrains Mono` (`tabularFigures` for clocks/timers).
- **7 Built-in Audio Chimes (`assets/audio/`):** `aurora_chime.wav`, `crystal_marimba.wav`, `glass_complete.wav`, `pulse_alarm.wav`, `radar_alert.wav`, `soft_harp.wav`, and `zen_bell.wav`.

---

## Windows & Android Build Guide

### Prerequisites
- Flutter SDK (`3.50+` / Dart `^3.14.0`) with Impeller enabled
- Windows 10/11 (Visual Studio C++ Desktop Workload for `.exe` builds)
- Android Studio / JDK 17+ (for `.apk` builds)

### Step-by-Step Commands
```powershell
# 1. Fetch Dart/Flutter packages
flutter pub get

# 2. Verify Stage 1–7 tests & build both Windows EXE and Android APK
powershell -ExecutionPolicy Bypass -File scripts/verify_stage.ps1 -Stage 1 -BuildWindows -BuildAndroid

# 3. Run directly on Windows desktop
flutter run -d windows

# 4. Run automated test suite
flutter test
```

### Included Automated Tests (`test/`)
- `stage1_foundation_test.dart` — Design tokens, theme switching & module registry
- `stage2_data_test.dart` — Drift SQLite WAL/FTS5 & repository CRUD
- `stage3_alarms_knowledge_test.dart` — NLP parser, alarms, backlinks & wiki-links
- `stage4_5_6_suite_test.dart` — Desktop widgets, capture, vibe-coder tools & vault
- `stage7_suite_test.dart` — LAN sync & end-to-end integration

---

## Codebase Map

<details>
<summary><b>Click to expand complete folder &amp; module layout</b></summary>

```text
MXCRO-Desk/
├── assets/
│   ├── audio/          # 7 bespoke WAV chimes & alerts
│   ├── fonts/          # PlusJakartaSans, NotoSansTamil, JetBrainsMono (offline TTF)
│   └── icons/          # SVG, PNG & ICO app + active/idle tray icons
├── docs/
│   ├── ARCHITECTURE.md # Full OS limits, taste spec & resource blueprint
│   └── supabase_schema.sql # Optional cloud outbox schema with RLS
├── lib/
│   ├── main.dart       # <1.5s cold-start entrypoint
│   ├── app/            # app.dart (Dynamic Island shell) & router.dart
│   ├── core/           # theme, motion, l10n (EN/தமிழ்), modules, utils
│   ├── data/           # Drift SQLite background isolate & repositories
│   └── features/       # notes, tasks, desktop_widgets, capture, vibe_coder, vault
├── android/            # Kotlin host (AlarmManager, BootReceiver, BiometricPrompt)
├── windows/            # Win32 C++ runner (mxcro_native_host.cpp, third_party/sqlite3.dll)
├── scripts/            # verify_stage.ps1 automated build/test verifier
└── test/               # Stage 1–7 Flutter test suites
```

</details>

---

## Release Package Download

> **Why is `MXCRO.DESK.zip` under GitHub Releases?** GitHub blocks pushing any single file larger than **100 MB** directly into a Git branch. The full **`MXCRO.DESK.zip` (`933.04 MB`)** package lives in the **Releases (`v1.0-release`)** tab of this exact same repository, right alongside the live source code above.

- **Download:** [MXCRO-Desk `v1.0-release` (`MXCRO.DESK.zip` · 933.04 MB)](https://github.com/mxcro-exe/MXCRO-Desk/releases/tag/v1.0-release)
- **License:** Proprietary — All Rights Reserved © mxcro (`LICENSE`) · Local build artifacts (`.dart_tool/`, `build/`, `android/.gradle/`, `local.properties`) stay cleanly ignored in Git.

---

## License & Author

**Built & Maintained by [mxcro (`mxcro-exe`)](https://github.com/mxcro-exe)**  
**Copyright © 2026–2027 mxcro (mxcro-exe). All Rights Reserved.**

This project (*MXCRO Desk — Cross-Platform Notes, Tasks & Widgets Suite*) is distributed under a **Proprietary Software License — All Rights Reserved**. See [`LICENSE`](./LICENSE) for full terms, third-party exclusions, and authorization contact details.

<div align="center">
<br/>
<img src="./assets/footer-wave.svg" alt="MXCRO Desk Dock Footer" width="100%"/>
</div>
