// lib/features/alarms/alarms_notifier.dart
// Riverpod 3.x providers & Anti-Snooze Challenge + OEM Diagnostic models.

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/alarm/alarm_engine.dart';
import '../../data/db/database_provider.dart';
import '../../data/db/mxcro_database.dart';

const _uuid = Uuid();
const _kOemChannel = MethodChannel('com.mxcro.desk/oem');

final alarmsListProvider = StreamProvider<List<Alarm>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.alarmsDao.watchAll();
});

final nextPendingAlarmProvider = Provider<Alarm?>((ref) {
  final alarms = ref.watch(alarmsListProvider).value ?? const [];
  final nowMs = DateTime.now().millisecondsSinceEpoch;
  for (final a in alarms) {
    if (a.state == 1 && a.fireAtMs >= nowMs - 60000) {
      return a;
    }
  }
  return null;
});

// ─── Anti-Snooze Challenge Model ─────────────────────────────────────────────

class AntiSnoozeChallenge {
  const AntiSnoozeChallenge({
    required this.kind,
    required this.prompt,
    required this.expectedAnswer,
    this.targetTaps = 10,
  });

  final String kind; // 'none' | 'math' | 'phrase' | 'shake'
  final String prompt;
  final String expectedAnswer;
  final int targetTaps;

  bool verifyAnswer(String input, {int shakeCount = 0}) {
    switch (kind) {
      case 'math':
        return input.trim() == expectedAnswer;
      case 'phrase':
        return input.trim().toLowerCase() == expectedAnswer.toLowerCase();
      case 'shake':
        return shakeCount >= targetTaps;
      case 'none':
      default:
        return true;
    }
  }
}

abstract final class AntiSnoozeGenerator {
  static const _phrases = [
    'FOCUS NOW',
    'STAY SHARP',
    'LOCK IN',
    'DISCIPLINE WINS',
  ];

  static AntiSnoozeChallenge create(String kind, {int? seed}) {
    final rng = math.Random(seed);
    switch (kind) {
      case 'math':
        final a = 14 + rng.nextInt(36);
        final b = 12 + rng.nextInt(29);
        return AntiSnoozeChallenge(
          kind: 'math',
          prompt: '$a + $b = ?',
          expectedAnswer: '${a + b}',
        );
      case 'phrase':
        final phrase = _phrases[rng.nextInt(_phrases.length)];
        return AntiSnoozeChallenge(
          kind: 'phrase',
          prompt: phrase,
          expectedAnswer: phrase,
        );
      case 'shake':
        return const AntiSnoozeChallenge(
          kind: 'shake',
          prompt: 'Shake phone or tap energy pad 10 times to dismiss',
          expectedAnswer: '',
          targetTaps: 10,
        );
      case 'none':
      default:
        return const AntiSnoozeChallenge(
          kind: 'none',
          prompt: '',
          expectedAnswer: '',
        );
    }
  }
}

// ─── OEM Diagnostics ─────────────────────────────────────────────────────────

enum AndroidOemVendor { xiaomi, oppo, vivo, samsung, generic, windows }

class OemDiagnostics {
  const OemDiagnostics({
    required this.vendor,
    required this.manufacturer,
    required this.brand,
    required this.sdkInt,
    required this.canScheduleExactAlarms,
    required this.isIgnoringBatteryOptimizations,
  });

  final AndroidOemVendor vendor;
  final String manufacturer;
  final String brand;
  final int sdkInt;
  final bool canScheduleExactAlarms;
  final bool isIgnoringBatteryOptimizations;

  String get displayName {
    switch (vendor) {
      case AndroidOemVendor.xiaomi:
        return 'Xiaomi / Redmi / POCO (MIUI / HyperOS)';
      case AndroidOemVendor.oppo:
        return 'Oppo / Realme / OnePlus (ColorOS)';
      case AndroidOemVendor.vivo:
        return 'Vivo / iQOO (FuntouchOS)';
      case AndroidOemVendor.samsung:
        return 'Samsung (OneUI)';
      case AndroidOemVendor.generic:
        return '$manufacturer ($brand)';
      case AndroidOemVendor.windows:
        return 'Windows Desktop (Event Timer + Task Scheduler)';
    }
  }

  static AndroidOemVendor classifyVendor(String manufacturer, String brand) {
    final m = '${manufacturer.toLowerCase()} ${brand.toLowerCase()}';
    if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) {
      return AndroidOemVendor.xiaomi;
    }
    if (m.contains('oppo') || m.contains('realme') || m.contains('oneplus')) {
      return AndroidOemVendor.oppo;
    }
    if (m.contains('vivo') || m.contains('iqoo')) {
      return AndroidOemVendor.vivo;
    }
    if (m.contains('samsung')) {
      return AndroidOemVendor.samsung;
    }
    return AndroidOemVendor.generic;
  }

  static Future<OemDiagnostics> load() async {
    if (Platform.isWindows) {
      return const OemDiagnostics(
        vendor: AndroidOemVendor.windows,
        manufacturer: 'Microsoft',
        brand: 'Windows',
        sdkInt: 0,
        canScheduleExactAlarms: true,
        isIgnoringBatteryOptimizations: true,
      );
    }
    if (!Platform.isAndroid) {
      return const OemDiagnostics(
        vendor: AndroidOemVendor.generic,
        manufacturer: 'Desktop',
        brand: 'Host',
        sdkInt: 0,
        canScheduleExactAlarms: true,
        isIgnoringBatteryOptimizations: true,
      );
    }
    try {
      final raw =
          await _kOemChannel.invokeMapMethod<String, dynamic>('getOemDiagnostics');
      final manufacturer = (raw?['manufacturer'] as String?) ?? 'Android';
      final brand = (raw?['brand'] as String?) ?? 'Generic';
      return OemDiagnostics(
        vendor: classifyVendor(manufacturer, brand),
        manufacturer: manufacturer,
        brand: brand,
        sdkInt: (raw?['sdkInt'] as num?)?.toInt() ?? 34,
        canScheduleExactAlarms:
            (raw?['canScheduleExactAlarms'] as bool?) ?? true,
        isIgnoringBatteryOptimizations:
            (raw?['isIgnoringBatteryOptimizations'] as bool?) ?? false,
      );
    } catch (e) {
      debugPrint('getOemDiagnostics fallback: $e');
      return const OemDiagnostics(
        vendor: AndroidOemVendor.generic,
        manufacturer: 'Android',
        brand: 'Unknown',
        sdkInt: 34,
        canScheduleExactAlarms: true,
        isIgnoringBatteryOptimizations: false,
      );
    }
  }

  static Future<void> openExactAlarmSettings() async {
    if (!Platform.isAndroid) return;
    try {
      await _kOemChannel.invokeMethod('openExactAlarmSettings');
    } catch (_) {}
  }

  static Future<void> openBatterySettings() async {
    if (!Platform.isAndroid) return;
    try {
      await _kOemChannel.invokeMethod('openBatteryOptimizationSettings');
    } catch (_) {}
  }

  static Future<void> openAutostartSettings() async {
    if (!Platform.isAndroid) return;
    try {
      await _kOemChannel.invokeMethod('openAutostartSettings');
    } catch (_) {}
  }
}

final oemDiagnosticsProvider = FutureProvider.autoDispose<OemDiagnostics>(
  (ref) => OemDiagnostics.load(),
);

// ─── Alarms Controller ───────────────────────────────────────────────────────

class AlarmsController extends Notifier<void> {
  @override
  void build() {}

  Future<String> scheduleCustom({
    required String title,
    String body = '',
    required DateTime fireAt,
    String alertMode = 'gentle_ping',
    String ringtonePath = 'aurora_chime.wav',
    String challenge = 'none',
  }) async {
    final id = _uuid.v4();
    await ref.read(alarmEngineProvider).schedule(
          alarmId: id,
          title: title.trim().isEmpty ? 'MXCRO Reminder' : title.trim(),
          body: body,
          fireAt: fireAt,
          alertMode: alertMode,
          ringtonePath: ringtonePath,
          challenge: challenge,
        );
    return id;
  }

  Future<void> snooze(String id, Duration duration) =>
      ref.read(alarmEngineProvider).snooze(id, duration);

  Future<void> markDone(String id) =>
      ref.read(alarmEngineProvider).markDone(id);

  Future<void> delete(String id) async {
    await ref.read(alarmEngineProvider).cancel(id);
    await ref.read(databaseProvider).alarmsDao.deleteAlarm(id);
  }
}

final alarmsControllerProvider = NotifierProvider<AlarmsController, void>(
  AlarmsController.new,
);
