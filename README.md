    <div align="center">

    <img src="./assets/live-banner.svg" alt="MXCRO DESK Live Animated Banner" width="100%"/>

    <br/>

    [![Download](https://img.shields.io/badge/PACKAGE-DOWNLOAD-0A84FF?style=for-the-badge&logo=github)](https://github.com/mxcro-exe/MXCRO-Desk/releases/tag/v1.0-release)
    [![Owner](https://img.shields.io/badge/MAINTAINER-mxcro--exe-0F172A?style=for-the-badge&logo=github)](https://github.com/mxcro-exe)
    [![Status](https://img.shields.io/badge/STATUS-PRODUCTION_READY-10B981?style=for-the-badge)]()

    </div>

    ---

    ## Overview

    Offline-first, Apple-ecosystem inspired productivity suite combining Notes, Tasks, Smart Reminders, Pinned Desktop Widgets, Screen Capture, OCR/QR, LAN Sync, and Vibe-Coder tools — built from one shared **Flutter + Riverpod 3.x** codebase with bilingual **English + தமிழ் (`Noto Sans Tamil`)** typography.

    > **Package Download:** [Download `MXCRO.DESK.zip` (933 MB)](https://github.com/mxcro-exe/MXCRO-Desk/releases/tag/v1.0-release)

    ## Key Highlights

    - **Zero-Load Module Off-Switch** — `Lite Mode`, `Focus / Work`, and `Vibe-Coder Pro` cleanly release listeners &amp; buffers.
- **Titanium Visual System** — `#0A0A0D` / `#F6F6F8`, Electric Cobalt `#0A84FF`, squircles &amp; Dynamic Island Live Activity pill.
- **Cross-Platform Engine** — Single codebase ships both Windows Desktop (`.exe`) and Android (`.apk`).
- **Packaged Release** — Full `MXCRO.DESK.zip` distribution available under Releases.

    ## Architecture

    ```mermaid
    flowchart LR
  UI["Titanium UI + Dynamic Island"] --> Core["Riverpod 3.x Core"]
  Core --> W["Widgets / Capture / OCR"]
  Core --> S["LAN / Cloud Sync"]
  Core --> V["Vibe-Coder & Focus Tools"]
    ```

    ## Structure

    | Component | Details |
    |---|---|
    | **Contents** | `lib/`, `android/`, `windows/`, `assets/`, `docs/ARCHITECTURE.md`, `scripts/`, `test/`, Release `MXCRO.DESK.zip` |
    | **Visuals** | `assets/live-banner.svg` & `assets/footer-wave.svg` |
    | **Release Package** | [Download `MXCRO.DESK.zip` (933 MB)](https://github.com/mxcro-exe/MXCRO-Desk/releases/tag/v1.0-release) |

    ## Quick Start

    ```powershell
flutter pub get
powershell -ExecutionPolicy Bypass -File scripts/verify_stage.ps1 -Stage 1 -BuildWindows -BuildAndroid
```

    ## Notes

    > Environment-specific secrets and local build artifacts stay excluded from version control.

    <div align="center">
    <br/>
    <img src="./assets/footer-wave.svg" alt="MXCRO DESK Footer" width="100%"/>
    </div>
