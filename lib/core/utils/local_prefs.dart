// lib/core/utils/local_prefs.dart
// Lightweight JSON preferences store for persisting theme, language, modules,
// hotkeys, and vault PINs without external plugin symlinks.
// Disabled automatically under FLUTTER_TEST unless a custom path is provided.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

class LocalPrefs {
  LocalPrefs._(this._file);

  static LocalPrefs? _instance;
  static LocalPrefs get instance => _instance ??= LocalPrefs._(_defaultFile());

  @visibleForTesting
  static void resetForTest([File? overrideFile]) {
    _instance = LocalPrefs._(overrideFile);
  }

  final File? _file;
  Map<String, dynamic>? _cache;

  static File? _defaultFile() {
    if (Platform.environment.containsKey('FLUTTER_TEST')) return null;
    try {
      final base = Platform.isWindows
          ? (Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path)
          : Directory.systemTemp.path;
      return File(p.join(base, 'MxcroDesk', 'mxcro_prefs.json'));
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _loadSync() {
    if (_file == null) return <String, dynamic>{};
    if (_cache != null) return _cache!;
    final f = _file;
    if (!f.existsSync()) {
      _cache = <String, dynamic>{};
      return _cache!;
    }
    try {
      final raw = jsonDecode(f.readAsStringSync());
      if (raw is Map<String, dynamic>) {
        _cache = Map<String, dynamic>.from(raw);
        return _cache!;
      }
    } catch (e) {
      debugPrint('LocalPrefs read skipped: $e');
    }
    _cache = <String, dynamic>{};
    return _cache!;
  }

  T? read<T>(String key) {
    final val = _loadSync()[key];
    return val is T ? val : null;
  }

  Map<String, dynamic>? readMap(String key) {
    final val = _loadSync()[key];
    return val is Map ? Map<String, dynamic>.from(val) : null;
  }

  Future<void> write(String key, Object? value) async {
    final f = _file;
    if (f == null) return;
    final map = _loadSync();
    if (value == null) {
      map.remove(key);
    } else {
      map[key] = value;
    }
    try {
      await f.parent.create(recursive: true);
      await f.writeAsString(const JsonEncoder.withIndent('  ').convert(map));
    } catch (e) {
      debugPrint('LocalPrefs write skipped: $e');
    }
  }
}
