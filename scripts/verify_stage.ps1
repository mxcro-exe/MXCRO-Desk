# scripts/verify_stage.ps1 - Portable Verification & Build Script
# Usage:
#   -Stage 1..7    -> stage verification label
#   -BuildWindows  -> build Windows Release EXE (uses VS 2022 CMake fallback)
#   -BuildAndroid  -> build Android Debug APK
param(
  [ValidateSet('1','2','3','4','5','6','7')]
  [string]$Stage = '7',
  [switch]$BuildWindows,
  [switch]$BuildAndroid
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
if (-not (Get-Command flutter -ErrorAction SilentlyContinue) -and (Test-Path "C:\flutter\bin")) {
  $env:Path = "C:\flutter\bin;$env:Path"
}

Write-Host "=== MXCRO Desk Stage $Stage Verification ===" -ForegroundColor Cyan

# -- Architecture guardrails ---------------------------------------------------
Write-Host "Checking architecture guardrails..."
$dartFiles = Get-ChildItem "$root\lib" -Recurse -Filter "*.dart" | Select-Object -ExpandProperty FullName

$violations = @()
foreach ($f in $dartFiles) {
  $content = Get-Content $f -Raw -ErrorAction SilentlyContinue
  if ($content -match 'extends ChangeNotifier') {
    $violations += "[FAIL] ChangeNotifier in $f"
  }
  if ($content -match "Color\(0xFF000000\)|Colors\.black[^O]") {
    $violations += "[FAIL] Pure black #000000 in $f (use #0A0A0D)"
  }
  if ($content -match 'PhosphorIcon') {
    $violations += "[FAIL] Phosphor icon in $f (use LucideIcons300)"
  }
}
if ($violations.Count -gt 0) {
  $violations | ForEach-Object { Write-Host $_ -ForegroundColor Red }
  throw "Architecture guardrail violations found."
}
Write-Host "[OK] Static Architecture & Taste Skill checks passed." -ForegroundColor Green

# -- flutter analyze -----------------------------------------------------------
Write-Host "Running flutter analyze..."
flutter analyze 2>&1 | Out-Host
if ($LASTEXITCODE -ne 0) { throw "flutter analyze failed." }
Write-Host "[OK] flutter analyze passed." -ForegroundColor Green

# -- flutter test --------------------------------------------------------------
Write-Host "Running flutter test..."
flutter test 2>&1 | Out-Host
if ($LASTEXITCODE -ne 0) { throw "flutter test failed." }
Write-Host "[OK] flutter test passed." -ForegroundColor Green

# -- Windows Release EXE -------------------------------------------------------
if ($BuildWindows) {
  Write-Host "Building Windows Release EXE..."
  $vs2026Cmake = "C:\Program Files\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"

  $builtViaFlutter = $false
  if (Test-Path $vs2026Cmake) {
    flutter build windows --release 2>&1 | Out-Host
    if ($LASTEXITCODE -eq 0) { $builtViaFlutter = $true }
  }

  if (-not $builtViaFlutter) {
    Write-Host "Using VS 2022 CMake for Windows Release build..." -ForegroundColor Yellow
    $cmake2022 = "C:\Program Files\Microsoft Visual Studio\2022\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
    $buildDir = "$root\build\windows\x64"
    if (-not (Test-Path $buildDir)) { New-Item -ItemType Directory -Force -Path $buildDir | Out-Null }

    & $cmake2022 -S "$root\windows" -B "$buildDir" -G "Visual Studio 17 2022" -A x64 2>&1 | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "CMake configure failed." }

    & $cmake2022 --build "$buildDir" --config Release --target INSTALL 2>&1 | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "CMake build failed." }
  }

  $exePath = "$root\build\windows\x64\runner\Release\mxcro_desk.exe"
  if (-not (Test-Path $exePath)) { throw "EXE not found after build: $exePath" }
  $exeMB = [math]::Round((Get-Item $exePath).Length / 1MB, 2)
  Write-Host "[OK] Windows EXE built: $exePath (${exeMB} MB)" -ForegroundColor Green

  $sqlite3Src = "$root\windows\third_party\sqlite3.dll"
  $sqlite3Dst = "$root\build\windows\x64\runner\Release\sqlite3.dll"
  if ((Test-Path $sqlite3Src) -and -not (Test-Path $sqlite3Dst)) {
    Copy-Item $sqlite3Src $sqlite3Dst
    Write-Host "[OK] sqlite3.dll copied to Release bundle." -ForegroundColor Green
  }
}

# -- Android Debug APK ---------------------------------------------------------
if ($BuildAndroid) {
  Write-Host "Building Android Debug APK..."
  flutter build apk --debug 2>&1 | Out-Host
  if ($LASTEXITCODE -ne 0) { throw "Android APK build failed." }

  $apkPath = "$root\build\app\outputs\flutter-apk\app-debug.apk"
  if (-not (Test-Path $apkPath)) { throw "APK not found after build: $apkPath" }
  $apkMB = [math]::Round((Get-Item $apkPath).Length / 1MB, 2)
  Write-Host "[OK] Android APK built: $apkPath (${apkMB} MB)" -ForegroundColor Green
}

Write-Host ""
Write-Host "=== Stage $Stage ALL VERIFICATIONS PASSED ===" -ForegroundColor Green
Write-Host "Ready to proceed to Stage $([int]$Stage + 1)." -ForegroundColor Cyan
