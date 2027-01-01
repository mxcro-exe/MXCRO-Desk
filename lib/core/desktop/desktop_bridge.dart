// lib/core/desktop/desktop_bridge.dart
// MethodChannel bridge to MxcroNativeHost (Windows C++ runner).
// Safe no-op on Android and headless FLUTTER_TEST environments.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _kDesktopChannel = MethodChannel('com.mxcro.desk/desktop');

class DesktopCallbackEvent {
  const DesktopCallbackEvent({required this.method, required this.args});

  final String method;
  final Map<String, dynamic> args;
}

class ScreenCaptureMeta {
  const ScreenCaptureMeta({
    required this.ok,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.path,
  });

  final bool ok;
  final int x;
  final int y;
  final int width;
  final int height;
  final String path;
}

class DesktopBridge {
  DesktopBridge({bool? enablePlatform})
      : _enabled = enablePlatform ??
            (!Platform.environment.containsKey('FLUTTER_TEST') &&
                Platform.isWindows) {
    if (_enabled) {
      _kDesktopChannel.setMethodCallHandler(_onNativeCall);
    }
  }

  final bool _enabled;
  final _events = StreamController<DesktopCallbackEvent>.broadcast();

  Stream<DesktopCallbackEvent> get events => _events.stream;

  Future<void> _onNativeCall(MethodCall call) async {
    final map = call.arguments is Map
        ? Map<String, dynamic>.from(call.arguments as Map)
        : <String, dynamic>{};
    _events.add(DesktopCallbackEvent(method: call.method, args: map));
  }

  Future<void> minimizeToTray() async {
    if (!_enabled) return;
    await _safeInvoke('minimizeToTray');
  }

  Future<void> restoreFromTray() async {
    if (!_enabled) return;
    await _safeInvoke('restoreFromTray');
  }

  Future<bool> registerHotkey(int id, int modifiers, int vk) async {
    if (!_enabled) return true;
    try {
      final res = await _kDesktopChannel.invokeMethod<bool>('registerHotkey', {
        'id': id,
        'modifiers': modifiers,
        'vk': vk,
      });
      return res ?? false;
    } catch (e) {
      debugPrint('registerHotkey skipped: $e');
      return false;
    }
  }

  Future<void> unregisterHotkey(int id) async {
    if (!_enabled) return;
    await _safeInvoke('unregisterHotkey', {'id': id});
  }

  Future<void> unregisterAllHotkeys() async {
    if (!_enabled) return;
    await _safeInvoke('unregisterAllHotkeys');
  }

  Future<void> setClipboardListening(bool enabled) async {
    if (!_enabled) return;
    await _safeInvoke('setClipboardListening', {'enabled': enabled});
  }

  Future<String> readClipboardText() async {
    if (_enabled) {
      try {
        return (await _kDesktopChannel.invokeMethod<String>(
              'readClipboardText',
            )) ??
            '';
      } catch (_) {}
    }
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      return data?.text ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<void> writeClipboardText(String text) async {
    if (_enabled) {
      await _safeInvoke('writeClipboardText', {'text': text});
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
  }

  Future<ScreenCaptureMeta?> captureVirtualScreen(String outPath) async {
    if (!_enabled) return null;
    try {
      final raw = await _kDesktopChannel.invokeMapMethod<String, dynamic>(
        'captureVirtualScreen',
        {'outPath': outPath},
      );
      if (raw == null) return null;
      return ScreenCaptureMeta(
        ok: (raw['ok'] as bool?) ?? false,
        x: (raw['x'] as num?)?.toInt() ?? 0,
        y: (raw['y'] as num?)?.toInt() ?? 0,
        width: (raw['width'] as num?)?.toInt() ?? 0,
        height: (raw['height'] as num?)?.toInt() ?? 0,
        path: outPath,
      );
    } catch (e) {
      debugPrint('captureVirtualScreen failed: $e');
      return null;
    }
  }

  Future<bool> captureRegionToClipboardAndFile({
    required int x,
    required int y,
    required int width,
    required int height,
    String outPath = '',
  }) async {
    if (!_enabled) return false;
    try {
      final ok = await _kDesktopChannel.invokeMethod<bool>(
        'captureRegionToClipboardAndFile',
        {
          'x': x,
          'y': y,
          'width': width,
          'height': height,
          'outPath': outPath,
        },
      );
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<String> samplePixelHex() async {
    if (!_enabled) return '#0A84FF';
    try {
      return (await _kDesktopChannel.invokeMethod<String>('samplePixelHex')) ??
          '#0A84FF';
    } catch (_) {
      return '#0A84FF';
    }
  }

  Future<bool> toggleActiveWindowTopmost() async {
    if (!_enabled) return false;
    try {
      return (await _kDesktopChannel.invokeMethod<bool>(
            'toggleActiveWindowTopmost',
          )) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setCaffeine(bool enabled) async {
    if (!_enabled) return;
    await _safeInvoke('setCaffeine', {'enabled': enabled});
  }

  Future<void> openPrtScSettings() async {
    if (!_enabled) return;
    await _safeInvoke('openPrtScSettings');
  }

  Future<void> spawnWidget({
    required String id,
    required String title,
    required String body,
    required int x,
    required int y,
    required int width,
    required int height,
    required bool locked,
    required String layerMode,
    bool hasCheckbox = false,
    bool checked = false,
  }) async {
    if (!_enabled) return;
    await _safeInvoke('spawnWidget', {
      'id': id,
      'title': title,
      'body': body,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'locked': locked,
      'layerMode': layerMode,
      'hasCheckbox': hasCheckbox,
      'checked': checked,
    });
  }

  Future<void> destroyWidget(String id) async {
    if (!_enabled) return;
    await _safeInvoke('destroyWidget', {'id': id});
  }

  Future<void> destroyAllWidgets() async {
    if (!_enabled) return;
    await _safeInvoke('destroyAllWidgets');
  }

  Future<double> getWorkingSetMb() async {
    if (!_enabled) return 0.0;
    try {
      return (await _kDesktopChannel.invokeMethod<double>('getWorkingSetMb')) ??
          0.0;
    } catch (_) {
      return 0.0;
    }
  }

  Future<void> _safeInvoke(String method, [Map<String, dynamic>? args]) async {
    try {
      await _kDesktopChannel.invokeMethod<void>(method, args);
    } catch (e) {
      debugPrint('DesktopBridge.$method skipped: $e');
    }
  }

  void dispose() {
    _events.close();
  }
}

final desktopBridgeProvider = Provider<DesktopBridge>((ref) {
  final bridge = DesktopBridge();
  ref.onDispose(bridge.dispose);
  return bridge;
});
