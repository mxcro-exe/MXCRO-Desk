# MXCRO Desk — System Architecture & Resource Blueprint

## 1. Design Direction & Taste Specification
- **Design Read:** Productivity workspace for power users and developers on Windows and Android, built in an Apple macOS Sequoia / iOS 18 physical-glass language with cool titanium neutrals, Electric Cobalt (`#0A84FF`) single accent lock, Double-Bezel nested squircles (`RoundedSuperellipseBorder`), and physically motivated spring motion.
- **Dials:** `DESIGN_VARIANCE: 7`, `MOTION_INTENSITY: 7`, `VISUAL_DENSITY: 5` (adapts cleanly between mobile spaciousness and desktop split-pane productivity).
- **Palette Lock:**
  - Dark Canvas: `#0A0A0D` (OLED off-black; never `#000000`) | Elevated Surface: `#13141A` | Recessed Bezel: `#0F1015`
  - Light Canvas: `#F6F6F8` (Apple system off-white) | Elevated Surface: `#FFFFFF` | Recessed Bezel: `#ECEEF2`
  - Single Primary Accent: **Apple Electric Cobalt `#0A84FF`** (Hover/Highlight `#4DA3FF`)
  - Semantic Status Only: Emerald `#10B981`, Amber `#F59E0B`, Rose `#EF4444`
- **Typography (Bundled Offline TTFs — zero network latency):**
  - Display & UI Sans: `Plus Jakarta Sans` (`weight` variable)
  - Tamil Script Fallback: `Noto Sans Tamil` with `height >= 1.5` so Tamil vowel diacritics (`ி ீ ு ூ ெ ே ை ொ ோ`) never clip
  - Technical / Keystroke / Code: `JetBrains Mono` (`tabularFigures` enabled for clocks, timers, and dimensions)
- **Iconography:** `lucide_icons_flutter` (`LucideIcons300` thin 1.55px stroke weight, compile-time subset tree-shaken) + `cupertino_icons` + custom vector SVG/ICO app & tray icons.

---

## 2. Shared Monorepo & Folder Structure

```text
MXCRO-Desk\
├── assets\                    # Audio chimes, offline fonts (Sans/Tamil/Mono), SVG/ICO icons
├── docs\
│   └── ARCHITECTURE.md        # System blueprint, OS limits, resource budgets
├── lib\
│   ├── main.dart              # Cold-start entrypoint (<1.5s budget)
│   ├── app\
│   │   ├── app.dart           # Root Material/Cupertino shell, Dynamic Island overlay, theme & locale
│   │   └── router.dart        # Declarative navigation + split-pane workspace tabs
│   ├── core\
│   │   ├── theme\             # Design tokens, Double-Bezel squircles, iridescent borders, glass, cursor glow
│   │   ├── motion\            # SpringSimulation presets, SignatureCheckboxCelebration, Dynamic Island morphs
│   │   ├── l10n\              # English + Tamil (தமிழ்) typed localization dictionary
│   │   ├── modules\           # Modular Feature-Toggle Engine ("Zero-Load Off-Switch") + Preset Profiles
│   │   └── utils\             # Platform guards, safe timers, formatters
│   ├── data\
│   │   ├── db\                # Stage 2: Drift SQLite on dedicated background Isolate + FTS5 + Outbox + Versions
│   │   └── repositories\      # Domain repositories backed by Drift streams
│   ├── features\
│   │   ├── notes\             # Stage 2: Hybrid block/markdown editor, /, [[Wiki-Links]], Graph, Flashcards, Time Machine
│   │   ├── tasks\             # Stage 2-3: Tasks, offline NLP parser, multi-sound alarms, anti-snooze challenges
│   │   ├── desktop_widgets\   # Stage 4: Windows Pinned Glass Widgets (drag/lock, wallpaper vs topmost)
│   │   ├── capture\           # Stage 4: PrtSc snipping overlay, auto-clipboard, annotator, lazy OCR/QR, GIF, eyedropper
│   │   ├── vibe_coder\        # Stage 5: AI Prompt Vault {{vars}}, JSON/JWT/Regex, .env vault, text expander, Pomodoro
│   │   ├── vault\             # Stage 5: Biometric / Windows Hello / PIN + Decoy Panic PIN
│   │   ├── continuity\        # Stage 6: LAN mDNS/WebSocket sync, Supabase Cloud Realtime, Hand-off, Backup (.zip/.md/.json)
│   │   └── settings\          # Stage 1+: Feature Modules toggles, presets, theme, language, hotkeys, OEM wizard
│   └── platform\
│       ├── windows\           # Win32 FFI hooks (WorkerW desktop layer, hotkeys, screen grab, OCR, tray, caffeine)
│       └── android\           # MethodChannel / EventChannel bridges (AlarmManager, OEM intents, Home Widget, Share target)
├── windows\                   # C++ Win32 runner + custom tray/hotkey/capture hooks
├── android\                   # Kotlin AlarmManager, BootReceiver, WorkManager, Glance/RemoteViews Widget
└── test\                      # Automated unit, widget, performance & module-unload verification suites
```

---

## 3. Modular Feature-Toggle Engine ("Zero-Load Off-Switch")

Every heavy subsystem implements `ModuleLifecycleAdapter`:
1. **`onLoad()`**: Allocates isolate/listener/hotkey/tray channel only when toggled ON.
2. **`onUnload()`**: Synchronously unregisters global Win32 hotkeys, destroys secondary widget windows, cancels stream subscriptions, clears in-memory LRU buffers, and yields **0 MB extra RAM / 0% CPU**.
3. **`LazyOnDemandEngine`**: OCR, PDF annotation, GIF recording, and QR decoding load strictly on user trigger and release native buffers immediately on completion.

### Preset Profiles
| Preset | Enabled Modules | Target Footprint |
|---|---|---|
| **Lite Mode** | Core Notes + Tasks + Local Alarms only | Windows Tray < 42 MB, Active < 78 MB |
| **Focus / Work Mode** | Notes + Tasks + Desktop Widgets + Pomodoro + Screen Capture + Knowledge Graph | Windows Active < 92 MB |
| **Vibe-Coder Pro Mode** | All modules enabled (Hotkeys, Clipboard, Vibe-Coder Tools, LAN + Cloud Sync, Lazy OCR/QR) | Windows Active < 100 MB (lazy engines unloaded when idle) |

---

## 4. Resource Justification & RAM/CPU Budget

| Package / Hook | Purpose | Idle RAM Impact | Idle CPU | Unload Strategy |
|---|---|---|---|---|
| `flutter_riverpod` (3.x) | State graph via `Notifier` / `AsyncNotifier` | ~1.2 MB | 0.0% | Event-driven providers with `autoDispose` |
| `drift` + `sqlite3` | Local SQLite + WAL + FTS5 on 1 background Isolate | ~4.5 MB | 0.0% | Persistent background DB isolate; query streams only |
| `lucide_icons_flutter` + `cupertino_icons` | Vector icon glyphs (`LucideIcons300` tree-shaken in release) | < 0.8 MB | 0.0% | Static subset font glyph atlas |
| `flutter_svg` | App/tray vector brand marks | < 0.3 MB | 0.0% | Cached once only when visible |
| Native `winmm.dll` FFI + Android `USAGE_ALARM` | Zero-bloat alarm & checkbox chime playback | 0 MB idle / ~0.5 MB playing | 0.0% | Zero native plugin symlinks; stops on dismiss |
| Win32 FFI (`ffi` / `win32`) | Global hotkeys, tray suspend, desktop layer, GDI capture | < 0.5 MB | 0.0% | `UnregisterHotKey` + window close on module OFF |
| `shelf` + `web_socket_channel` | Local LAN sync server/client (Stage 6) | 0 MB OFF / ~2.5 MB ON | 0.0% | Socket closed immediately when `lanSync` is OFF |
| `supabase_flutter` | Free-tier cloud delta sync (Stage 6) | 0 MB OFF / ~3.8 MB ON | 0.0% | Initialized & subscribed only when `cloudSync` is ON |

---

## 5. OS & OEM Engineering Candor (Real Limits & Workarounds)

1. **Windows Tray RAM (< 55 MB) vs. Active GPU Swapchain RAM (< 100 MB):**
   - Keeping a visible Flutter window allocates DX11/ANGLE/Impeller textures and framebuffers (~85–115 MB).
   - **Workaround:** On minimize-to-tray, the Win32 host hides the window (`ShowWindow(SW_HIDE)`), trims the process working set (`EmptyWorkingSet` / `SetProcessWorkingSetSize`), and pauses Dart animation tickers while leaving only the lightweight Win32 message loop + registered global hotkey `WM_HOTKEY` listener active -> dropping tray footprint under **55 MB**.
2. **Windows `PrintScreen` (`PrtSc`) Override:**
   - Windows 11 intercepts `VK_SNAPSHOT` (`PrtSc`) for Snipping Tool via `KeyboardSettings` (`PrintScreenKeyForSnippingEnabled`).
   - **Workaround:** Register `Ctrl + Shift + S` / `Alt + PrintScreen` reliably, attempt `VK_SNAPSHOT` hook when permitted, and provide a 1-click deep-link to Windows Accessibility Keyboard Settings + optional registry helper in Settings to disable system `PrtSc` hijacking.
3. **Desktop-Pinned Widgets on `Win + D` (Show Desktop):**
   - Standard `HWND_BOTTOM` windows still minimize when the user presses `Win + D` (`MinimizeAll`).
   - **Workaround:** Reparent or anchor Desktop-Pinned mode against the `Progman` / `WorkerW` desktop wallpaper sibling hierarchy (`SetWindowPos` + `WS_EX_TOOLWINDOW` + `WS_EX_NOACTIVATE`) so widgets survive `Win + D` cleanly, with instant switch to `HWND_TOPMOST` for Always-On-Top mode.
4. **Android OEM Battery Killers (Xiaomi MIUI/HyperOS, Oppo ColorOS, Vivo FuntouchOS, Samsung OneUI):**
   - OEMs aggressively terminate background receivers without a persistent foreground service.
   - **Workaround:** Zero persistent foreground service; schedule exact alarms via `AlarmManager.setAlarmClock` / `setExactAndAllowWhileIdle` (`SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`) + `BOOT_COMPLETED` restore + periodic `WorkManager` integrity check + built-in OEM Reliability Wizard deep-linking directly to vendor Autostart & Unrestricted Battery settings.
5. **Supabase Free Tier 7-Day Inactivity Auto-Pause:**
   - Free-tier projects pause after 7 days of zero API activity.
   - **Workaround:** Local SQLite + Outbox queue guarantees zero data loss if paused; optional lightweight daily metadata ping while app is active + clear UI banner with 1-tap Supabase dashboard resume link if a `540`/`503` paused-project error occurs.
