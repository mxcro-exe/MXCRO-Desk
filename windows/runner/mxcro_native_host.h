#ifndef RUNNER_MXCRO_NATIVE_HOST_H_
#define RUNNER_MXCRO_NATIVE_HOST_H_

#include <flutter/flutter_engine.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>

#include <map>
#include <memory>
#include <string>
#include <vector>

struct PinnedWidgetWindow {
  std::string id;
  std::wstring title;
  std::wstring body;
  std::string layer_mode;  // "desktop" | "always_on_top"
  bool is_locked = false;
  bool is_checked = false;
  bool has_checkbox = false;
  HWND hwnd = nullptr;
  int x = 100;
  int y = 100;
  int width = 300;
  int height = 190;
};

class MxcroNativeHost {
 public:
  MxcroNativeHost(HWND main_hwnd, flutter::FlutterEngine* engine);
  ~MxcroNativeHost();

  // Handles custom Win32 messages on the main window. Returns true if handled.
  bool HandleWindowMessage(HWND hwnd, UINT message, WPARAM wparam,
                           LPARAM lparam, LRESULT* result);

  void MinimizeToTray();
  void RestoreFromTray();
  void DestroyAllWidgets();
  void Cleanup();

  // Called by desktop widget window proc
  LRESULT WidgetWindowProc(HWND hwnd, UINT msg, WPARAM wparam, LPARAM lparam);

 private:
  void SetupChannels();
  void EnsureTrayIcon();
  void RemoveTrayIcon();
  void ShowTrayContextMenu();
  void ShowTrayToast(const std::string& title, const std::string& body);

  bool RegisterGlobalHotkey(int id, UINT modifiers, UINT vk);
  void UnregisterGlobalHotkey(int id);
  void UnregisterAllHotkeys();

  void EnableClipboardListener(bool enable);
  std::string ReadClipboardText();
  void WriteClipboardText(const std::string& text);
  bool CopyScreenRegionToClipboardAndFile(int x, int y, int w, int h,
                                          const std::string& out_bmp_path);
  bool CaptureVirtualScreenToFile(const std::string& out_bmp_path,
                                  int* out_x, int* out_y,
                                  int* out_w, int* out_h);
  std::string SampleCursorPixelHex();
  bool ToggleActiveWindowTopmost();
  void SetCaffeine(bool enabled);

  // Desktop Pinned Widgets
  void EnsureWidgetClass();
  void SpawnOrUpdateWidget(const std::string& id, const std::string& title,
                           const std::string& body, int x, int y, int w, int h,
                           bool locked, const std::string& layer_mode,
                           bool has_checkbox, bool checked);
  void DestroyWidget(const std::string& id);
  void ApplyWidgetLayer(PinnedWidgetWindow& widget);
  void PaintWidget(HWND hwnd, PinnedWidgetWindow& widget);
  PinnedWidgetWindow* FindWidgetByHwnd(HWND hwnd);

  static LRESULT CALLBACK StaticWidgetProc(HWND hwnd, UINT msg, WPARAM wparam,
                                           LPARAM lparam);

  HWND main_hwnd_;
  flutter::FlutterEngine* engine_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      desktop_channel_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      toast_channel_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      voice_channel_;

  bool tray_active_ = false;
  bool clipboard_listening_ = false;
  bool widget_class_registered_ = false;
  bool caffeine_active_ = false;
  bool voice_recording_ = false;
  std::vector<int> registered_hotkeys_;
  std::map<std::string, PinnedWidgetWindow> widgets_;

  // Widget drag state
  HWND dragging_hwnd_ = nullptr;
  POINT drag_start_cursor_{};
  POINT drag_start_window_{};
};

#endif  // RUNNER_MXCRO_NATIVE_HOST_H_
