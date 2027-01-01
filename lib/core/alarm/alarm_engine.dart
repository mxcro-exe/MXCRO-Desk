// lib/core/alarm/alarm_engine.dart
// Cross-platform alarm engine — zero paid services, zero polling.
//
// Android: MethodChannel -> Kotlin AlarmManager (SCHEDULE_EXACT_ALARM) + BOOT_COMPLETED
// Windows: Event-driven Dart Timer (when running) + schtasks one-shot wake fallback
// RAM: ~0.1 MB engine overhead.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/database_provider.dart';
import '../../data/db/mxcro_database.dart';
import '../utils/chime_player.dart';

const _kAlarmChannel = MethodChannel('com.mxcro.desk/alarm');
const _kToastChannel = MethodChannel('com.mxcro.desk/toast');

final alarmEngineProvider = Provider<AlarmEngine>((ref) {
  final db = ref.watch(databaseProvider);
  final chime = ref.watch(chimePlayerProvider);
  final engine = AlarmEngine(db.alarmsDao, chime);
  ref.onDispose(engine.dispose);
  return engine;
});

class AlarmEvent {
  const AlarmEvent({
    required this.alarmId,
    required this.title,
    required this.body,
    required this.alertMode,
    required this.ringtonePath,
    required this.challenge,
  });

  final String alarmId;
  final String title;
  final String body;
  final String alertMode;
  final String ringtonePath;
  final String challenge;
}

class AlarmEngine {
  AlarmEngine(this._dao, this._chime, {bool? enableOsHooks})
      : _enableOsHooks =
            enableOsHooks ?? !Platform.environment.containsKey('FLUTTER_TEST') {
    _init();
  }

  final AlarmsDao _dao;
  final ChimePlayer _chime;
  final bool _enableOsHooks;
  StreamSubscription<List<Alarm>>? _sub;
  final _firedController = StreamController<AlarmEvent>.broadcast();
  final _windowsTimers = <String, Timer>{};

  Stream<AlarmEvent> get onAlarmFired => _firedController.stream;

  void _init() {
    if (_enableOsHooks && (Platform.isAndroid || Platform.isWindows)) {
      _kAlarmChannel.setMethodCallHandler(_handlePlatformCall);
    }
    _sub = _dao.watchPending().listen(_syncAlarms);
  }

  Future<void> _handlePlatformCall(MethodCall call) async {
    if (call.method == 'alarmFired') {
      final args = call.arguments;
      if (args is Map) {
        final id = args['id'] as String?;
        if (id != null) await _onAlarmFired(id);
      }
    }
  }

  Future<void> _syncAlarms(List<Alarm> alarms) async {
    for (final alarm in alarms) {
      await _scheduleAlarm(alarm);
    }
  }

  Future<void> schedule({
    required String alarmId,
    required String title,
    required String body,
    required DateTime fireAt,
    String? linkedTaskId,
    String? linkedNoteId,
    String alertMode = 'gentle_ping',
    String ringtonePath = 'aurora_chime.wav',
    String rrule = '',
    String challenge = 'none',
  }) async {
    final companion = AlarmsCompanion.insert(
      id: alarmId,
      linkedTaskId: Value(linkedTaskId),
      linkedNoteId: Value(linkedNoteId),
      title: title,
      body: Value(body),
      fireAtMs: fireAt.millisecondsSinceEpoch,
      alertMode: Value(alertMode),
      ringtonePath: Value(ringtonePath),
      rrule: Value(rrule.isEmpty ? null : rrule),
      challenge: Value(challenge),
      state: const Value(1),
    );
    await _dao.upsert(companion);
  }

  Future<void> cancel(String alarmId) async {
    await _dao.setState(alarmId, 0);
    _windowsTimers.remove(alarmId)?.cancel();
    if (Platform.isAndroid) {
      try {
        await _kAlarmChannel.invokeMethod('cancelAlarm', {'id': alarmId});
      } catch (e) {
        debugPrint('cancelAlarm skipped: $e');
      }
    }
  }

  Future<void> snooze(String alarmId, Duration duration) async {
    final alarm = await _dao.getById(alarmId);
    if (alarm == null) return;
    await _chime.stop();
    final newFireAt = DateTime.now().add(duration);
    await _dao.upsert(AlarmsCompanion(
      id: Value(alarmId),
      fireAtMs: Value(newFireAt.millisecondsSinceEpoch),
      state: const Value(1),
      updatedAt: Value(DateTime.now()),
    ));
    final updated = await _dao.getById(alarmId);
    if (updated != null) {
      await _scheduleAlarm(updated);
    }
  }

  Future<void> markDone(String alarmId) async {
    await _chime.stop();
    await _dao.setState(alarmId, 3);
    _windowsTimers.remove(alarmId)?.cancel();
    if (Platform.isAndroid) {
      try {
        await _kAlarmChannel.invokeMethod('cancelAlarm', {'id': alarmId});
      } catch (e) {
        debugPrint('cancelAlarm skipped: $e');
      }
    }
  }

  Future<void> _scheduleAlarm(Alarm alarm) async {
    if (!_enableOsHooks) return;
    if (Platform.isAndroid) {
      await _scheduleAndroid(alarm);
    } else if (Platform.isWindows) {
      await _scheduleWindows(alarm);
    }
  }

  Future<void> _scheduleAndroid(Alarm alarm) async {
    try {
      await _kAlarmChannel.invokeMethod('scheduleAlarm', {
        'id': alarm.id,
        'title': alarm.title,
        'body': alarm.body,
        'fireAtMs': alarm.fireAtMs,
        'alertMode': alarm.alertMode,
        'ringtonePath': alarm.ringtonePath,
        'challenge': alarm.challenge,
        'rrule': alarm.rrule ?? '',
      });
    } on PlatformException catch (e) {
      if (e.code == 'PERMISSION_DENIED') {
        try {
          await _kAlarmChannel.invokeMethod('scheduleApproximate', {
            'id': alarm.id,
            'title': alarm.title,
            'body': alarm.body,
            'fireAtMs': alarm.fireAtMs,
          });
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('scheduleAndroid skipped: $e');
    }
  }

  Future<void> _scheduleWindows(Alarm alarm) async {
    final fireAt = DateTime.fromMillisecondsSinceEpoch(alarm.fireAtMs);
    final delay = fireAt.difference(DateTime.now());

    if (delay.isNegative) {
      await _onAlarmFired(alarm.id);
      return;
    }

    _windowsTimers[alarm.id]?.cancel();
    _windowsTimers[alarm.id] = Timer(delay, () => _onAlarmFired(alarm.id));

    if (delay.inMinutes >= 2) {
      _registerWindowsTaskScheduler(alarm, fireAt);
    }
  }

  void _registerWindowsTaskScheduler(Alarm alarm, DateTime fireAt) {
    final timeStr =
        '${fireAt.hour.toString().padLeft(2, '0')}:${fireAt.minute.toString().padLeft(2, '0')}';
    final dateStr =
        '${fireAt.month.toString().padLeft(2, '0')}/${fireAt.day.toString().padLeft(2, '0')}/${fireAt.year}';
    final exePath = Platform.resolvedExecutable;
    final safePrefix =
        alarm.id.length >= 8 ? alarm.id.substring(0, 8) : alarm.id;
    final taskName = 'MxcroDesk_Alarm_$safePrefix';

    Process.run('schtasks', [
      '/Create',
      '/F',
      '/SC',
      'ONCE',
      '/TN',
      taskName,
      '/TR',
      '"$exePath" --alarm-id=${alarm.id}',
      '/ST',
      timeStr,
      '/SD',
      dateStr,
    ]).ignore();
  }

  Future<void> _onAlarmFired(String alarmId) async {
    final alarm = await _dao.getById(alarmId);
    if (alarm == null || alarm.state != 1) return;

    await _dao.setState(alarmId, 2);
    await _chime.previewAlarmTone(
      alarm.ringtonePath,
      loop: alarm.alertMode == 'persistent_alarm',
    );
    _showToast(alarm);

    _firedController.add(AlarmEvent(
      alarmId: alarm.id,
      title: alarm.title,
      body: alarm.body,
      alertMode: alarm.alertMode,
      ringtonePath: alarm.ringtonePath,
      challenge: alarm.challenge,
    ));
  }

  void _showToast(Alarm alarm) {
    try {
      if (Platform.isWindows) {
        _kToastChannel.invokeMethod('showToast', {
          'id': alarm.id,
          'title': alarm.title,
          'body': alarm.body,
          'actions': ['Mark Done', 'Snooze 5m', 'Snooze 15m'],
        }).ignore();
      } else if (Platform.isAndroid) {
        _kAlarmChannel.invokeMethod('showNotification', {
          'id': alarm.id,
          'title': alarm.title,
          'body': alarm.body,
          'alertMode': alarm.alertMode,
          'ringtonePath': alarm.ringtonePath,
          'challenge': alarm.challenge,
        }).ignore();
      }
    } catch (e) {
      debugPrint('showToast skipped: $e');
    }
  }

  Future<void> rescheduleAll() async {
    final alarms = await _dao.getDueAlarms(
      DateTime.now().add(const Duration(days: 365)),
    );
    for (final alarm in alarms) {
      await _scheduleAlarm(alarm);
    }
  }

  void dispose() {
    _sub?.cancel();
    for (final t in _windowsTimers.values) {
      t.cancel();
    }
    _windowsTimers.clear();
    _firedController.close();
  }
}
