#include "mxcro_native_host.h"

#include <mmsystem.h>
#include <psapi.h>
#include <shellapi.h>
#include <windowsx.h>

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>

namespace {

constexpr UINT kTrayCallbackMessage = WM_APP + 101;
constexpr UINT kTrayIconId = 5001;
constexpr UINT kMenuRestore = 9001;
constexpr UINT kMenuQuickNote = 9002;
constexpr UINT kMenuQuickReminder = 9003;
constexpr UINT kMenuSnip = 9004;
constexpr UINT kMenuExit = 9005;

constexpr wchar_t kWidgetClassName[] = L"MxcroPinnedGlassWidget";

std::wstring Utf8ToWide(const std::string& str) {
  if (str.empty()) return L"";
  int len = ::MultiByteToWideChar(CP_UTF8, 0, str.c_str(), -1, nullptr, 0);
  if (len <= 0) return L"";
  std::wstring out(static_cast<size_t>(len), L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, str.c_str(), -1, out.data(), len);
  if (!out.empty() && out.back() == L'\0') out.pop_back();
  return out;
}

std::string WideToUtf8(const std::wstring& wstr) {
  if (wstr.empty()) return "";
  int len = ::WideCharToMultiByte(CP_UTF8, 0, wstr.c_str(), -1, nullptr, 0,
                                  nullptr, nullptr);
  if (len <= 0) return "";
  std::string out(static_cast<size_t>(len), '\0');
  ::WideCharToMultiByte(CP_UTF8, 0, wstr.c_str(), -1, out.data(), len, nullptr,
                        nullptr);
  if (!out.empty() && out.back() == '\0') out.pop_back();
  return out;
}

std::string GetStringArg(const flutter::EncodableMap& args, const char* key,
                         const std::string& fallback = "") {
  auto it = args.find(flutter::EncodableValue(key));
  if (it != args.end()) {
    if (const auto* s = std::get_if<std::string>(&it->second)) {
      return *s;
    }
  }
  return fallback;
}

int GetIntArg(const flutter::EncodableMap& args, const char* key,
              int fallback = 0) {
  auto it = args.find(flutter::EncodableValue(key));
  if (it != args.end()) {
    if (const auto* v = std::get_if<int32_t>(&it->second)) return *v;
    if (const auto* v64 = std::get_if<int64_t>(&it->second)) {
      return static_cast<int>(*v64);
    }
  }
  return fallback;
}

bool GetBoolArg(const flutter::EncodableMap& args, const char* key,
                bool fallback = false) {
  auto it = args.find(flutter::EncodableValue(key));
  if (it != args.end()) {
    if (const auto* b = std::get_if<bool>(&it->second)) return *b;
  }
  return fallback;
}

// Re-anchors HWND right above desktop wallpaper icons if WorkerW is present,
// otherwise uses HWND_BOTTOM | SWP_NOACTIVATE.
void AnchorToDesktopLayer(HWND widget_hwnd) {
  ::SetWindowPos(widget_hwnd, HWND_BOTTOM, 0, 0, 0, 0,
                 SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
}

}  // namespace

MxcroNativeHost::MxcroNativeHost(HWND main_hwnd, flutter::FlutterEngine* engine)
    : main_hwnd_(main_hwnd), engine_(engine) {
  SetupChannels();
  EnsureTrayIcon();
}

MxcroNativeHost::~MxcroNativeHost() { Cleanup(); }

void MxcroNativeHost::Cleanup() {
  if (voice_recording_) {
    ::mciSendStringW(L"close mxcrorec", nullptr, 0, nullptr);
    voice_recording_ = false;
  }
  ::PlaySoundW(nullptr, nullptr, 0);
  SetCaffeine(false);
  EnableClipboardListener(false);
  UnregisterAllHotkeys();
  DestroyAllWidgets();
  RemoveTrayIcon();
}

void MxcroNativeHost::SetupChannels() {
  if (!engine_) return;
  auto* messenger = engine_->messenger();

  toast_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "com.mxcro.desk/toast",
          &flutter::StandardMethodCodec::GetInstance());
  toast_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == "showToast") {
          if (const auto* args =
                  std::get_if<flutter::EncodableMap>(call.arguments())) {
            ShowTrayToast(GetStringArg(*args, "title", "MXCRO Desk"),
                          GetStringArg(*args, "body", ""));
          }
          result->Success();
        } else {
          result->NotImplemented();
        }
      });

  desktop_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "com.mxcro.desk/desktop",
          &flutter::StandardMethodCodec::GetInstance());
  desktop_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        const auto* args = std::get_if<flutter::EncodableMap>(call.arguments());
        const std::string& method = call.method_name();

        if (method == "minimizeToTray") {
          MinimizeToTray();
          result->Success();
        } else if (method == "restoreFromTray") {
          RestoreFromTray();
          result->Success();
        } else if (method == "registerHotkey" && args) {
          int id = GetIntArg(*args, "id");
          UINT mods = static_cast<UINT>(GetIntArg(*args, "modifiers"));
          UINT vk = static_cast<UINT>(GetIntArg(*args, "vk"));
          bool ok = RegisterGlobalHotkey(id, mods, vk);
          result->Success(flutter::EncodableValue(ok));
        } else if (method == "unregisterHotkey" && args) {
          UnregisterGlobalHotkey(GetIntArg(*args, "id"));
          result->Success();
        } else if (method == "unregisterAllHotkeys") {
          UnregisterAllHotkeys();
          result->Success();
        } else if (method == "setClipboardListening" && args) {
          EnableClipboardListener(GetBoolArg(*args, "enabled"));
          result->Success();
        } else if (method == "readClipboardText") {
          result->Success(flutter::EncodableValue(ReadClipboardText()));
        } else if (method == "writeClipboardText" && args) {
          WriteClipboardText(GetStringArg(*args, "text"));
          result->Success();
        } else if (method == "captureVirtualScreen" && args) {
          int vx = 0, vy = 0, vw = 0, vh = 0;
          std::string path = GetStringArg(*args, "outPath");
          bool ok = CaptureVirtualScreenToFile(path, &vx, &vy, &vw, &vh);
          flutter::EncodableMap resp;
          resp[flutter::EncodableValue("ok")] = flutter::EncodableValue(ok);
          resp[flutter::EncodableValue("x")] = flutter::EncodableValue(vx);
          resp[flutter::EncodableValue("y")] = flutter::EncodableValue(vy);
          resp[flutter::EncodableValue("width")] = flutter::EncodableValue(vw);
          resp[flutter::EncodableValue("height")] = flutter::EncodableValue(vh);
          result->Success(flutter::EncodableValue(resp));
        } else if (method == "captureRegionToClipboardAndFile" && args) {
          int x = GetIntArg(*args, "x");
          int y = GetIntArg(*args, "y");
          int w = GetIntArg(*args, "width");
          int h = GetIntArg(*args, "height");
          std::string out_path = GetStringArg(*args, "outPath");
          bool ok = CopyScreenRegionToClipboardAndFile(x, y, w, h, out_path);
          result->Success(flutter::EncodableValue(ok));
        } else if (method == "samplePixelHex") {
          result->Success(flutter::EncodableValue(SampleCursorPixelHex()));
        } else if (method == "toggleActiveWindowTopmost") {
          result->Success(
              flutter::EncodableValue(ToggleActiveWindowTopmost()));
        } else if (method == "setCaffeine" && args) {
          SetCaffeine(GetBoolArg(*args, "enabled"));
          result->Success();
        } else if (method == "openPrtScSettings") {
          ::ShellExecuteW(nullptr, L"open",
                          L"ms-settings:easeofaccess-keyboard", nullptr,
                          nullptr, SW_SHOWNORMAL);
          result->Success();
        } else if (method == "spawnWidget" && args) {
          SpawnOrUpdateWidget(
              GetStringArg(*args, "id"), GetStringArg(*args, "title"),
              GetStringArg(*args, "body"), GetIntArg(*args, "x", 120),
              GetIntArg(*args, "y", 120), GetIntArg(*args, "width", 300),
              GetIntArg(*args, "height", 185), GetBoolArg(*args, "locked"),
              GetStringArg(*args, "layerMode", "desktop"),
              GetBoolArg(*args, "hasCheckbox"), GetBoolArg(*args, "checked"));
          result->Success();
        } else if (method == "destroyWidget" && args) {
          DestroyWidget(GetStringArg(*args, "id"));
          result->Success();
        } else if (method == "destroyAllWidgets") {
          DestroyAllWidgets();
          result->Success();
        } else if (method == "getWorkingSetMb") {
          PROCESS_MEMORY_COUNTERS pmc{};
          double mb = 0.0;
          if (::GetProcessMemoryInfo(::GetCurrentProcess(), &pmc, sizeof(pmc))) {
            mb = static_cast<double>(pmc.WorkingSetSize) / (1024.0 * 1024.0);
          }
          result->Success(flutter::EncodableValue(mb));
        } else {
          result->NotImplemented();
        }
      });

  voice_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "com.mxcro.desk/voice",
          &flutter::StandardMethodCodec::GetInstance());
  voice_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        const auto* args = std::get_if<flutter::EncodableMap>(call.arguments());
        const std::string& method = call.method_name();
        if (method == "startRecording") {
          if (voice_recording_) {
            ::mciSendStringW(L"close mxcrorec", nullptr, 0, nullptr);
            voice_recording_ = false;
          }
          ::mciSendStringW(L"close mxcrorec", nullptr, 0, nullptr);
          MCIERROR open_err = ::mciSendStringW(
              L"open new Type waveaudio Alias mxcrorec", nullptr, 0, nullptr);
          if (open_err != 0) {
            result->Success(flutter::EncodableValue(false));
            return;
          }
          MCIERROR rec_err =
              ::mciSendStringW(L"record mxcrorec", nullptr, 0, nullptr);
          voice_recording_ = (rec_err == 0);
          result->Success(flutter::EncodableValue(voice_recording_));
        } else if (method == "stopRecording" && args) {
          std::string out_path = GetStringArg(*args, "outPath");
          if (!voice_recording_ || out_path.empty()) {
            ::mciSendStringW(L"close mxcrorec", nullptr, 0, nullptr);
            voice_recording_ = false;
            result->Success(flutter::EncodableValue(false));
            return;
          }
          ::mciSendStringW(L"stop mxcrorec", nullptr, 0, nullptr);
          std::wstring cmd =
              L"save mxcrorec \"" + Utf8ToWide(out_path) + L"\"";
          MCIERROR save_err =
              ::mciSendStringW(cmd.c_str(), nullptr, 0, nullptr);
          ::mciSendStringW(L"close mxcrorec", nullptr, 0, nullptr);
          voice_recording_ = false;
          result->Success(flutter::EncodableValue(save_err == 0));
        } else if (method == "playAudio" && args) {
          std::wstring wpath = Utf8ToWide(GetStringArg(*args, "path"));
          BOOL ok = ::PlaySoundW(
              wpath.c_str(), nullptr, SND_FILENAME | SND_ASYNC | SND_NODEFAULT);
          result->Success(flutter::EncodableValue(ok != FALSE));
        } else if (method == "stopAudio") {
          ::PlaySoundW(nullptr, nullptr, 0);
          result->Success();
        } else {
          result->NotImplemented();
        }
      });
}

void MxcroNativeHost::EnsureTrayIcon() {
  if (tray_active_ || !main_hwnd_) return;
  NOTIFYICONDATAW nid{};
  nid.cbSize = sizeof(NOTIFYICONDATAW);
  nid.hWnd = main_hwnd_;
  nid.uID = kTrayIconId;
  nid.uFlags = NIF_ICON | NIF_MESSAGE | NIF_TIP;
  nid.uCallbackMessage = kTrayCallbackMessage;

  wchar_t exe_path[MAX_PATH]{};
  ::GetModuleFileNameW(nullptr, exe_path, MAX_PATH);
  std::wstring exe_dir(exe_path);
  auto slash = exe_dir.find_last_of(L"\\/");
  if (slash != std::wstring::npos) exe_dir = exe_dir.substr(0, slash);
  std::wstring ico_path =
      exe_dir + L"\\data\\flutter_assets\\assets\\icons\\mxcro_tray_idle.ico";

  HICON icon = static_cast<HICON>(::LoadImageW(
      nullptr, ico_path.c_str(), IMAGE_ICON, 16, 16, LR_LOADFROMFILE));
  if (!icon) {
    icon = ::LoadIconW(::GetModuleHandleW(nullptr), MAKEINTRESOURCEW(101));
  }
  if (!icon) {
    icon = ::LoadIconW(nullptr, IDI_APPLICATION);
  }
  nid.hIcon = icon;
  wcscpy_s(nid.szTip, L"MXCRO Desk");

  if (::Shell_NotifyIconW(NIM_ADD, &nid)) {
    tray_active_ = true;
  }
}

void MxcroNativeHost::RemoveTrayIcon() {
  if (!tray_active_ || !main_hwnd_) return;
  NOTIFYICONDATAW nid{};
  nid.cbSize = sizeof(NOTIFYICONDATAW);
  nid.hWnd = main_hwnd_;
  nid.uID = kTrayIconId;
  ::Shell_NotifyIconW(NIM_DELETE, &nid);
  tray_active_ = false;
}

void MxcroNativeHost::ShowTrayToast(const std::string& title,
                                    const std::string& body) {
  EnsureTrayIcon();
  if (!tray_active_) return;
  NOTIFYICONDATAW nid{};
  nid.cbSize = sizeof(NOTIFYICONDATAW);
  nid.hWnd = main_hwnd_;
  nid.uID = kTrayIconId;
  nid.uFlags = NIF_INFO;
  nid.dwInfoFlags = NIIF_INFO | NIIF_NOSOUND;
  std::wstring wt = Utf8ToWide(title);
  std::wstring wb = Utf8ToWide(body.empty() ? "Reminder triggered" : body);
  wcsncpy_s(nid.szInfoTitle, wt.c_str(), _TRUNCATE);
  wcsncpy_s(nid.szInfo, wb.c_str(), _TRUNCATE);
  ::Shell_NotifyIconW(NIM_MODIFY, &nid);
}

void MxcroNativeHost::ShowTrayContextMenu() {
  POINT pt{};
  ::GetCursorPos(&pt);
  HMENU menu = ::CreatePopupMenu();
  if (!menu) return;
  ::AppendMenuW(menu, MF_STRING, kMenuRestore, L"Open MXCRO Desk");
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu, MF_STRING, kMenuQuickNote, L"Quick Note (Ctrl+Alt+N)");
  ::AppendMenuW(menu, MF_STRING, kMenuQuickReminder,
                L"Quick Reminder (Ctrl+Alt+R)");
  ::AppendMenuW(menu, MF_STRING, kMenuSnip, L"Screen Snip (Ctrl+Shift+S)");
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu, MF_STRING, kMenuExit, L"Quit MXCRO Desk");

  ::SetForegroundWindow(main_hwnd_);
  UINT cmd = static_cast<UINT>(
      ::TrackPopupMenu(menu, TPM_RETURNCMD | TPM_RIGHTBUTTON, pt.x, pt.y, 0,
                       main_hwnd_, nullptr));
  ::DestroyMenu(menu);

  if (cmd == kMenuRestore) {
    RestoreFromTray();
  } else if (cmd == kMenuExit) {
    Cleanup();
    ::PostQuitMessage(0);
  } else if (cmd == kMenuQuickNote || cmd == kMenuQuickReminder ||
             cmd == kMenuSnip) {
    RestoreFromTray();
    if (desktop_channel_) {
      flutter::EncodableMap payload;
      payload[flutter::EncodableValue("action")] = flutter::EncodableValue(
          cmd == kMenuQuickNote
              ? "quick_note"
              : (cmd == kMenuQuickReminder ? "quick_reminder" : "screen_snip"));
      desktop_channel_->InvokeMethod("trayAction",
                                     std::make_unique<flutter::EncodableValue>(
                                         payload));
    }
  }
}

void MxcroNativeHost::MinimizeToTray() {
  EnsureTrayIcon();
  ::ShowWindow(main_hwnd_, SW_HIDE);
  // Trim unused GPU swapchain / working set pages to target < 55 MB tray idle.
  ::SetProcessWorkingSetSize(::GetCurrentProcess(), static_cast<SIZE_T>(-1),
                             static_cast<SIZE_T>(-1));
}

void MxcroNativeHost::RestoreFromTray() {
  ::ShowWindow(main_hwnd_, SW_RESTORE);
  ::SetForegroundWindow(main_hwnd_);
}

bool MxcroNativeHost::HandleWindowMessage(HWND hwnd, UINT message, WPARAM wparam,
                                          LPARAM lparam, LRESULT* result) {
  if (message == kTrayCallbackMessage) {
    if (lparam == WM_LBUTTONDBLCLK || lparam == WM_LBUTTONUP) {
      RestoreFromTray();
      *result = 0;
      return true;
    }
    if (lparam == WM_RBUTTONUP) {
      ShowTrayContextMenu();
      *result = 0;
      return true;
    }
  }

  if (message == WM_HOTKEY) {
    if (desktop_channel_) {
      flutter::EncodableMap payload;
      payload[flutter::EncodableValue("id")] =
          flutter::EncodableValue(static_cast<int32_t>(wparam));
      desktop_channel_->InvokeMethod(
          "hotkeyTriggered",
          std::make_unique<flutter::EncodableValue>(payload));
    }
    *result = 0;
    return true;
  }

  if (message == WM_CLIPBOARDUPDATE && clipboard_listening_) {
    std::string text = ReadClipboardText();
    if (!text.empty() && desktop_channel_) {
      flutter::EncodableMap payload;
      payload[flutter::EncodableValue("text")] = flutter::EncodableValue(text);
      desktop_channel_->InvokeMethod(
          "clipboardUpdated",
          std::make_unique<flutter::EncodableValue>(payload));
    }
    *result = 0;
    return true;
  }

  return false;
}

bool MxcroNativeHost::RegisterGlobalHotkey(int id, UINT modifiers, UINT vk) {
  UnregisterGlobalHotkey(id);
  if (::RegisterHotKey(main_hwnd_, id, modifiers | MOD_NOREPEAT, vk)) {
    registered_hotkeys_.push_back(id);
    return true;
  }
  return false;
}

void MxcroNativeHost::UnregisterGlobalHotkey(int id) {
  ::UnregisterHotKey(main_hwnd_, id);
  registered_hotkeys_.erase(
      std::remove(registered_hotkeys_.begin(), registered_hotkeys_.end(), id),
      registered_hotkeys_.end());
}

void MxcroNativeHost::UnregisterAllHotkeys() {
  for (int id : registered_hotkeys_) {
    ::UnregisterHotKey(main_hwnd_, id);
  }
  registered_hotkeys_.clear();
}

void MxcroNativeHost::EnableClipboardListener(bool enable) {
  if (enable == clipboard_listening_) return;
  if (enable) {
    if (::AddClipboardFormatListener(main_hwnd_)) {
      clipboard_listening_ = true;
    }
  } else {
    ::RemoveClipboardFormatListener(main_hwnd_);
    clipboard_listening_ = false;
  }
}

std::string MxcroNativeHost::ReadClipboardText() {
  if (!::OpenClipboard(main_hwnd_)) return "";
  std::string out;
  HANDLE hdata = ::GetClipboardData(CF_UNICODETEXT);
  if (hdata) {
    const wchar_t* ptr = static_cast<const wchar_t*>(::GlobalLock(hdata));
    if (ptr) {
      out = WideToUtf8(ptr);
      ::GlobalUnlock(hdata);
    }
  }
  ::CloseClipboard();
  return out;
}

void MxcroNativeHost::WriteClipboardText(const std::string& text) {
  std::wstring wide = Utf8ToWide(text);
  SIZE_T bytes = (wide.size() + 1) * sizeof(wchar_t);
  HGLOBAL hmem = ::GlobalAlloc(GMEM_MOVEABLE, bytes);
  if (!hmem) return;
  void* dst = ::GlobalLock(hmem);
  if (dst) {
    memcpy(dst, wide.c_str(), bytes);
    ::GlobalUnlock(hmem);
  }
  if (::OpenClipboard(main_hwnd_)) {
    ::EmptyClipboard();
    ::SetClipboardData(CF_UNICODETEXT, hmem);
    ::CloseClipboard();
  } else {
    ::GlobalFree(hmem);
  }
}

bool MxcroNativeHost::CaptureVirtualScreenToFile(const std::string& out_bmp_path,
                                                 int* out_x, int* out_y,
                                                 int* out_w, int* out_h) {
  int vx = ::GetSystemMetrics(SM_XVIRTUALSCREEN);
  int vy = ::GetSystemMetrics(SM_YVIRTUALSCREEN);
  int vw = ::GetSystemMetrics(SM_CXVIRTUALSCREEN);
  int vh = ::GetSystemMetrics(SM_CYVIRTUALSCREEN);
  *out_x = vx;
  *out_y = vy;
  *out_w = vw;
  *out_h = vh;
  return CopyScreenRegionToClipboardAndFile(vx, vy, vw, vh, out_bmp_path);
}

bool MxcroNativeHost::CopyScreenRegionToClipboardAndFile(
    int x, int y, int w, int h, const std::string& out_bmp_path) {
  if (w <= 0 || h <= 0) return false;
  HDC hdc_screen = ::GetDC(nullptr);
  HDC hdc_mem = ::CreateCompatibleDC(hdc_screen);
  HBITMAP hbm = ::CreateCompatibleBitmap(hdc_screen, w, h);
  HGDIOBJ old_obj = ::SelectObject(hdc_mem, hbm);
  ::BitBlt(hdc_mem, 0, 0, w, h, hdc_screen, x, y, SRCCOPY | CAPTUREBLT);

  BITMAPINFOHEADER bi{};
  bi.biSize = sizeof(BITMAPINFOHEADER);
  bi.biWidth = w;
  bi.biHeight = h;
  bi.biPlanes = 1;
  bi.biBitCount = 32;
  bi.biCompression = BI_RGB;

  DWORD bmp_size = static_cast<DWORD>(w) * static_cast<DWORD>(h) * 4;
  std::vector<uint8_t> pixels(bmp_size);
  ::GetDIBits(hdc_mem, hbm, 0, static_cast<UINT>(h), pixels.data(),
              reinterpret_cast<BITMAPINFO*>(&bi), DIB_RGB_COLORS);

  // Write CF_DIB directly to Windows Clipboard (zero-click Ctrl+V ready!)
  HGLOBAL hmem =
      ::GlobalAlloc(GMEM_MOVEABLE, sizeof(BITMAPINFOHEADER) + bmp_size);
  if (hmem) {
    uint8_t* ptr = static_cast<uint8_t*>(::GlobalLock(hmem));
    if (ptr) {
      memcpy(ptr, &bi, sizeof(BITMAPINFOHEADER));
      memcpy(ptr + sizeof(BITMAPINFOHEADER), pixels.data(), bmp_size);
      ::GlobalUnlock(hmem);
      if (::OpenClipboard(main_hwnd_)) {
        ::EmptyClipboard();
        ::SetClipboardData(CF_DIB, hmem);
        ::CloseClipboard();
      } else {
        ::GlobalFree(hmem);
      }
    } else {
      ::GlobalFree(hmem);
    }
  }

  // Optionally save BMP file for in-app annotator / OCR
  if (!out_bmp_path.empty()) {
    BITMAPFILEHEADER bfh{};
    bfh.bfType = 0x4D42;  // "BM"
    bfh.bfOffBits = sizeof(BITMAPFILEHEADER) + sizeof(BITMAPINFOHEADER);
    bfh.bfSize = bfh.bfOffBits + bmp_size;
    std::ofstream ofs(Utf8ToWide(out_bmp_path), std::ios::binary);
    if (ofs.is_open()) {
      ofs.write(reinterpret_cast<const char*>(&bfh), sizeof(bfh));
      ofs.write(reinterpret_cast<const char*>(&bi), sizeof(bi));
      ofs.write(reinterpret_cast<const char*>(pixels.data()), bmp_size);
    }
  }

  ::SelectObject(hdc_mem, old_obj);
  ::DeleteObject(hbm);
  ::DeleteDC(hdc_mem);
  ::ReleaseDC(nullptr, hdc_screen);
  return true;
}

std::string MxcroNativeHost::SampleCursorPixelHex() {
  POINT pt{};
  ::GetCursorPos(&pt);
  HDC hdc = ::GetDC(nullptr);
  COLORREF color = ::GetPixel(hdc, pt.x, pt.y);
  ::ReleaseDC(nullptr, hdc);
  int r = GetRValue(color);
  int g = GetGValue(color);
  int b = GetBValue(color);
  char buf[16]{};
  std::snprintf(buf, sizeof(buf), "#%02X%02X%02X", r, g, b);
  return std::string(buf);
}

bool MxcroNativeHost::ToggleActiveWindowTopmost() {
  HWND fg = ::GetForegroundWindow();
  if (!fg || fg == main_hwnd_) return false;
  LONG_PTR ex = ::GetWindowLongPtrW(fg, GWL_EXSTYLE);
  bool currently_top = (ex & WS_EX_TOPMOST) != 0;
  ::SetWindowPos(fg, currently_top ? HWND_NOTOPMOST : HWND_TOPMOST, 0, 0, 0, 0,
                 SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
  return !currently_top;
}

void MxcroNativeHost::SetCaffeine(bool enabled) {
  if (enabled == caffeine_active_) return;
  caffeine_active_ = enabled;
  if (enabled) {
    ::SetThreadExecutionState(ES_CONTINUOUS | ES_DISPLAY_REQUIRED |
                              ES_SYSTEM_REQUIRED);
  } else {
    ::SetThreadExecutionState(ES_CONTINUOUS);
  }
}

void MxcroNativeHost::EnsureWidgetClass() {
  if (widget_class_registered_) return;
  WNDCLASSEXW wc{};
  wc.cbSize = sizeof(WNDCLASSEXW);
  wc.lpfnWndProc = MxcroNativeHost::StaticWidgetProc;
  wc.hInstance = ::GetModuleHandleW(nullptr);
  wc.hCursor = ::LoadCursorW(nullptr, IDC_ARROW);
  wc.lpszClassName = kWidgetClassName;
  ::RegisterClassExW(&wc);
  widget_class_registered_ = true;
}

void MxcroNativeHost::SpawnOrUpdateWidget(
    const std::string& id, const std::string& title, const std::string& body,
    int x, int y, int w, int h, bool locked, const std::string& layer_mode,
    bool has_checkbox, bool checked) {
  EnsureWidgetClass();
  auto& widget = widgets_[id];
  widget.id = id;
  widget.title = Utf8ToWide(title);
  widget.body = Utf8ToWide(body);
  widget.x = x;
  widget.y = y;
  widget.width = w > 180 ? w : 180;
  widget.height = h > 110 ? h : 110;
  widget.is_locked = locked;
  widget.layer_mode = layer_mode;
  widget.has_checkbox = has_checkbox;
  widget.is_checked = checked;

  if (!widget.hwnd) {
    DWORD ex_style = WS_EX_LAYERED | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE;
    widget.hwnd = ::CreateWindowExW(
        ex_style, kWidgetClassName, widget.title.c_str(), WS_POPUP, widget.x,
        widget.y, widget.width, widget.height, nullptr, nullptr,
        ::GetModuleHandleW(nullptr), this);
    ::SetLayeredWindowAttributes(widget.hwnd, 0, 236, LWA_ALPHA);
    HRGN rgn =
        ::CreateRoundRectRgn(0, 0, widget.width + 1, widget.height + 1, 22, 22);
    ::SetWindowRgn(widget.hwnd, rgn, TRUE);
    ::ShowWindow(widget.hwnd, SW_SHOWNOACTIVATE);
    ::UpdateWindow(widget.hwnd);
  } else {
    ::SetWindowPos(widget.hwnd, nullptr, widget.x, widget.y, widget.width,
                   widget.height, SWP_NOZORDER | SWP_NOACTIVATE);
  }

  ApplyWidgetLayer(widget);
  ::RedrawWindow(widget.hwnd, nullptr, nullptr,
                 RDW_INVALIDATE | RDW_UPDATENOW | RDW_FRAME);
}

void MxcroNativeHost::ApplyWidgetLayer(PinnedWidgetWindow& widget) {
  if (!widget.hwnd) return;
  if (widget.layer_mode == "always_on_top") {
    ::SetWindowPos(widget.hwnd, HWND_TOPMOST, 0, 0, 0, 0,
                   SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE | SWP_SHOWWINDOW);
  } else {
    ::SetWindowPos(widget.hwnd, HWND_NOTOPMOST, 0, 0, 0, 0,
                   SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
    AnchorToDesktopLayer(widget.hwnd);
  }
}

void MxcroNativeHost::DestroyWidget(const std::string& id) {
  auto it = widgets_.find(id);
  if (it == widgets_.end()) return;
  if (it->second.hwnd) {
    ::DestroyWindow(it->second.hwnd);
  }
  widgets_.erase(it);
}

void MxcroNativeHost::DestroyAllWidgets() {
  for (auto& kv : widgets_) {
    if (kv.second.hwnd) {
      ::DestroyWindow(kv.second.hwnd);
      kv.second.hwnd = nullptr;
    }
  }
  widgets_.clear();
}

PinnedWidgetWindow* MxcroNativeHost::FindWidgetByHwnd(HWND hwnd) {
  for (auto& kv : widgets_) {
    if (kv.second.hwnd == hwnd) return &kv.second;
  }
  return nullptr;
}

LRESULT CALLBACK MxcroNativeHost::StaticWidgetProc(HWND hwnd, UINT msg,
                                                   WPARAM wparam,
                                                   LPARAM lparam) {
  MxcroNativeHost* host = nullptr;
  if (msg == WM_NCCREATE) {
    auto* cs = reinterpret_cast<CREATESTRUCTW*>(lparam);
    host = static_cast<MxcroNativeHost*>(cs->lpCreateParams);
    ::SetWindowLongPtrW(hwnd, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(host));
  } else {
    host = reinterpret_cast<MxcroNativeHost*>(
        ::GetWindowLongPtrW(hwnd, GWLP_USERDATA));
  }
  if (host) return host->WidgetWindowProc(hwnd, msg, wparam, lparam);
  return ::DefWindowProcW(hwnd, msg, wparam, lparam);
}

LRESULT MxcroNativeHost::WidgetWindowProc(HWND hwnd, UINT msg, WPARAM wparam,
                                          LPARAM lparam) {
  auto* widget = FindWidgetByHwnd(hwnd);
  if (!widget) return ::DefWindowProcW(hwnd, msg, wparam, lparam);

  switch (msg) {
    case WM_PAINT:
      PaintWidget(hwnd, *widget);
      return 0;

    case WM_LBUTTONDOWN: {
      int mx = GET_X_LPARAM(lparam);
      int my = GET_Y_LPARAM(lparam);

      // Top-right Lock toggle hit rect
      if (mx >= widget->width - 54 && my <= 38) {
        widget->is_locked = !widget->is_locked;
        ::InvalidateRect(hwnd, nullptr, TRUE);
        if (desktop_channel_) {
          flutter::EncodableMap payload;
          payload[flutter::EncodableValue("id")] =
              flutter::EncodableValue(widget->id);
          payload[flutter::EncodableValue("locked")] =
              flutter::EncodableValue(widget->is_locked);
          desktop_channel_->InvokeMethod(
              "widgetLockToggled",
              std::make_unique<flutter::EncodableValue>(payload));
        }
        return 0;
      }

      // Checkbox hit rect if task widget
      if (widget->has_checkbox && mx <= 36 && my <= 42) {
        widget->is_checked = !widget->is_checked;
        ::InvalidateRect(hwnd, nullptr, TRUE);
        if (desktop_channel_) {
          flutter::EncodableMap payload;
          payload[flutter::EncodableValue("id")] =
              flutter::EncodableValue(widget->id);
          payload[flutter::EncodableValue("checked")] =
              flutter::EncodableValue(widget->is_checked);
          desktop_channel_->InvokeMethod(
              "widgetToggled",
              std::make_unique<flutter::EncodableValue>(payload));
        }
        return 0;
      }

      if (!widget->is_locked) {
        dragging_hwnd_ = hwnd;
        ::GetCursorPos(&drag_start_cursor_);
        RECT rc{};
        ::GetWindowRect(hwnd, &rc);
        drag_start_window_ = {rc.left, rc.top};
        ::SetCapture(hwnd);
      }
      return 0;
    }

    case WM_MOUSEMOVE: {
      if (dragging_hwnd_ == hwnd) {
        POINT cur{};
        ::GetCursorPos(&cur);
        int nx = drag_start_window_.x + (cur.x - drag_start_cursor_.x);
        int ny = drag_start_window_.y + (cur.y - drag_start_cursor_.y);

        // 16px magnetic screen-edge snapping on active monitor work area
        HMONITOR mon = ::MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
        MONITORINFO mi{};
        mi.cbSize = sizeof(MONITORINFO);
        if (::GetMonitorInfoW(mon, &mi)) {
          constexpr int kSnap = 16;
          if (std::abs(nx - mi.rcWork.left) <= kSnap) nx = mi.rcWork.left;
          if (std::abs((nx + widget->width) - mi.rcWork.right) <= kSnap) {
            nx = mi.rcWork.right - widget->width;
          }
          if (std::abs(ny - mi.rcWork.top) <= kSnap) ny = mi.rcWork.top;
          if (std::abs((ny + widget->height) - mi.rcWork.bottom) <= kSnap) {
            ny = mi.rcWork.bottom - widget->height;
          }
        }

        widget->x = nx;
        widget->y = ny;
        ::SetWindowPos(hwnd, nullptr, nx, ny, 0, 0,
                       SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
      }
      return 0;
    }

    case WM_LBUTTONUP: {
      if (dragging_hwnd_ == hwnd) {
        dragging_hwnd_ = nullptr;
        ::ReleaseCapture();
        if (desktop_channel_) {
          flutter::EncodableMap payload;
          payload[flutter::EncodableValue("id")] =
              flutter::EncodableValue(widget->id);
          payload[flutter::EncodableValue("x")] =
              flutter::EncodableValue(widget->x);
          payload[flutter::EncodableValue("y")] =
              flutter::EncodableValue(widget->y);
          desktop_channel_->InvokeMethod(
              "widgetMoved",
              std::make_unique<flutter::EncodableValue>(payload));
        }
      }
      return 0;
    }
  }
  return ::DefWindowProcW(hwnd, msg, wparam, lparam);
}

void MxcroNativeHost::PaintWidget(HWND hwnd, PinnedWidgetWindow& widget) {
  PAINTSTRUCT ps{};
  HDC hdc = ::BeginPaint(hwnd, &ps);
  RECT rc{0, 0, widget.width, widget.height};

  // Obsidian Apple Glass background
  HBRUSH bg = ::CreateSolidBrush(RGB(20, 22, 29));
  ::FillRect(hdc, &rc, bg);
  ::DeleteObject(bg);

  // Specular Cobalt border
  HPEN pen = ::CreatePen(PS_SOLID, 2,
                         widget.is_locked ? RGB(10, 132, 255) : RGB(58, 66, 86));
  HGDIOBJ old_pen = ::SelectObject(hdc, pen);
  HGDIOBJ old_brush = ::SelectObject(hdc, ::GetStockObject(NULL_BRUSH));
  ::RoundRect(hdc, 1, 1, widget.width - 1, widget.height - 1, 20, 20);
  ::SelectObject(hdc, old_brush);
  ::SelectObject(hdc, old_pen);
  ::DeleteObject(pen);

  ::SetBkMode(hdc, TRANSPARENT);
  HFONT title_font = ::CreateFontW(
      17, 0, 0, 0, FW_SEMIBOLD, FALSE, FALSE, FALSE, DEFAULT_CHARSET,
      OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, CLEARTYPE_QUALITY,
      DEFAULT_PITCH | FF_SWISS, L"Segoe UI");
  HFONT body_font = ::CreateFontW(
      14, 0, 0, 0, FW_NORMAL, FALSE, FALSE, FALSE, DEFAULT_CHARSET,
      OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, CLEARTYPE_QUALITY,
      DEFAULT_PITCH | FF_SWISS, L"Segoe UI");

  int left_pad = 16;
  if (widget.has_checkbox) {
    RECT cb{14, 15, 32, 33};
    HBRUSH cb_bg = ::CreateSolidBrush(
        widget.is_checked ? RGB(10, 132, 255) : RGB(32, 36, 48));
    ::FillRect(hdc, &cb, cb_bg);
    ::DeleteObject(cb_bg);
    if (widget.is_checked) {
      HPEN tick = ::CreatePen(PS_SOLID, 2, RGB(255, 255, 255));
      HGDIOBJ old_tick = ::SelectObject(hdc, tick);
      ::MoveToEx(hdc, 18, 24, nullptr);
      ::LineTo(hdc, 22, 28);
      ::LineTo(hdc, 29, 19);
      ::SelectObject(hdc, old_tick);
      ::DeleteObject(tick);
    }
    left_pad = 42;
  }

  // Lock badge top-right
  ::SetTextColor(hdc,
                 widget.is_locked ? RGB(10, 132, 255) : RGB(148, 163, 184));
  HGDIOBJ old_font = ::SelectObject(hdc, body_font);
  RECT lock_rc{widget.width - 42, 12, widget.width - 12, 32};
  ::DrawTextW(hdc, widget.is_locked ? L"LOCK" : L"DRAG", -1, &lock_rc,
              DT_RIGHT | DT_SINGLELINE);

  // Title
  ::SelectObject(hdc, title_font);
  ::SetTextColor(hdc, RGB(248, 250, 252));
  RECT title_rc{left_pad, 13, widget.width - 48, 38};
  ::DrawTextW(hdc, widget.title.c_str(), -1, &title_rc,
              DT_LEFT | DT_END_ELLIPSIS | DT_SINGLELINE);

  // Body
  ::SelectObject(hdc, body_font);
  ::SetTextColor(hdc, RGB(148, 163, 184));
  RECT body_rc{16, 44, widget.width - 16, widget.height - 14};
  ::DrawTextW(hdc, widget.body.c_str(), -1, &body_rc, DT_LEFT | DT_WORDBREAK);

  ::SelectObject(hdc, old_font);
  ::DeleteObject(title_font);
  ::DeleteObject(body_font);
  ::EndPaint(hwnd, &ps);
}
