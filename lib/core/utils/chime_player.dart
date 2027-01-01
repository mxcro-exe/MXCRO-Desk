import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef _PlaySoundWNative = Int32 Function(
  Pointer<Utf16> pszSound,
  IntPtr hmod,
  Uint32 fdwSound,
);
typedef _PlaySoundWDart = int Function(
  Pointer<Utf16> pszSound,
  int hmod,
  int fdwSound,
);

/// Zero-overhead native audio engine:
/// - Windows: pure Dart FFI -> winmm.dll PlaySoundW (< 0.1 MB RAM, no plugin symlinks)
/// - Android: MethodChannel('com.mxcro.desk/audio') -> Kotlin USAGE_ALARM MediaPlayer
class ChimePlayer {
  static const MethodChannel _channel = MethodChannel('com.mxcro.desk/audio');
  static const int _sndAsync = 0x0001;
  static const int _sndNoDefault = 0x0002;
  static const int _sndLoop = 0x0008;
  static const int _sndFilename = 0x00020000;

  _PlaySoundWDart? _playSoundW;
  bool soundEnabled = true;

  _PlaySoundWDart? _ensureWinmm() {
    if (_playSoundW != null) return _playSoundW;
    if (!Platform.isWindows) return null;
    try {
      final winmm = DynamicLibrary.open('winmm.dll');
      _playSoundW = winmm.lookupFunction<_PlaySoundWNative, _PlaySoundWDart>(
        'PlaySoundW',
      );
      return _playSoundW;
    } catch (e) {
      debugPrint('winmm load skipped: $e');
      return null;
    }
  }

  Future<String?> _resolveWindowsWavPath(String assetRelativePath) async {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final bundled = File(
      '$exeDir\\data\\flutter_assets\\assets\\$assetRelativePath'
          .replaceAll('/', '\\'),
    );
    if (await bundled.exists()) {
      return bundled.path;
    }

    // Fallback: extract asset into local cache directory (e.g. dev/test host)
    final cacheBase = Platform.environment['LOCALAPPDATA'] ??
        Directory.systemTemp.path;
    final outFile = File(
      '$cacheBase\\MxcroDesk\\assets\\$assetRelativePath'.replaceAll('/', '\\'),
    );
    if (!await outFile.exists()) {
      final bytes = await rootBundle.load('assets/$assetRelativePath');
      await outFile.parent.create(recursive: true);
      await outFile.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
    }
    return outFile.path;
  }

  Future<void> playCompletionChime() async {
    if (!soundEnabled) return;
    await _playInternal('audio/glass_complete.wav', loop: false, volume: 0.45);
  }

  Future<void> previewAlarmTone(
    String tonePathOrName, {
    bool loop = false,
    double volume = 0.75,
  }) async {
    final isAbsolute =
        tonePathOrName.contains(':\\') || tonePathOrName.startsWith('/');
    if (isAbsolute) {
      await _playFileInternal(tonePathOrName, loop: loop, volume: volume);
      return;
    }
    final normalized = tonePathOrName.startsWith('audio/')
        ? tonePathOrName
        : 'audio/$tonePathOrName';
    await _playInternal(normalized, loop: loop, volume: volume);
  }

  Future<void> _playFileInternal(
    String filePath, {
    required bool loop,
    required double volume,
  }) async {
    try {
      if (Platform.isWindows) {
        final fn = _ensureWinmm();
        if (fn == null || !await File(filePath).exists()) return;
        final ptr = filePath.toNativeUtf16();
        try {
          final flags =
              _sndFilename | _sndAsync | _sndNoDefault | (loop ? _sndLoop : 0);
          fn(ptr, 0, flags);
        } finally {
          calloc.free(ptr);
        }
        return;
      }
      if (Platform.isAndroid) {
        await _channel.invokeMethod<void>('playFile', {
          'path': filePath,
          'loop': loop,
          'volume': volume,
        });
      }
    } catch (e) {
      debugPrint('ChimePlayer file skipped: $e');
    }
  }

  Future<void> _playInternal(
    String assetRel, {
    required bool loop,
    required double volume,
  }) async {
    try {
      if (Platform.isWindows) {
        final fn = _ensureWinmm();
        if (fn == null) return;
        final wavPath = await _resolveWindowsWavPath(assetRel);
        if (wavPath == null) return;
        final ptr = wavPath.toNativeUtf16();
        try {
          final flags =
              _sndFilename | _sndAsync | _sndNoDefault | (loop ? _sndLoop : 0);
          fn(ptr, 0, flags);
        } finally {
          calloc.free(ptr);
        }
        return;
      }

      if (Platform.isAndroid) {
        await _channel.invokeMethod<void>('playAsset', {
          'asset': 'assets/$assetRel',
          'loop': loop,
          'volume': volume,
        });
      }
    } catch (e) {
      // Safe no-op inside headless widget tests or before Stage 3 Kotlin handler.
      debugPrint('ChimePlayer skipped: $e');
    }
  }

  Future<void> stop() async {
    try {
      if (Platform.isWindows) {
        final fn = _ensureWinmm();
        fn?.call(nullptr, 0, 0);
        return;
      }
      if (Platform.isAndroid) {
        await _channel.invokeMethod<void>('stop');
      }
    } catch (_) {}
  }

  Future<void> dispose() async {
    await stop();
  }
}

final chimePlayerProvider = Provider<ChimePlayer>((ref) {
  final player = ChimePlayer();
  ref.onDispose(() {
    player.dispose();
  });
  return player;
});
