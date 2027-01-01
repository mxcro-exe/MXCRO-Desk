// lib/features/vibe_coder/pomodoro_notifier.dart
// Stage 5 Pomodoro Dynamic Island Engine + Distraction Dimmer + Caffeine.
// Disposes timer completely when FeatureModuleId.pomodoroFocus is turned OFF.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/desktop/desktop_bridge.dart';
import '../../core/modules/feature_module.dart';
import '../../core/utils/chime_player.dart';

class PomodoroState {
  const PomodoroState({
    this.totalSeconds = 25 * 60,
    this.remainingSeconds = 25 * 60,
    this.isRunning = false,
    this.isBreak = false,
    this.caffeineEnabled = false,
    this.completedSessions = 0,
  });

  final int totalSeconds;
  final int remainingSeconds;
  final bool isRunning;
  final bool isBreak;
  final bool caffeineEnabled;
  final int completedSessions;

  double get progress => totalSeconds <= 0
      ? 0.0
      : (1.0 - (remainingSeconds / totalSeconds)).clamp(0.0, 1.0);

  String get formattedClock {
    final mins = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  PomodoroState copyWith({
    int? totalSeconds,
    int? remainingSeconds,
    bool? isRunning,
    bool? isBreak,
    bool? caffeineEnabled,
    int? completedSessions,
  }) =>
      PomodoroState(
        totalSeconds: totalSeconds ?? this.totalSeconds,
        remainingSeconds: remainingSeconds ?? this.remainingSeconds,
        isRunning: isRunning ?? this.isRunning,
        isBreak: isBreak ?? this.isBreak,
        caffeineEnabled: caffeineEnabled ?? this.caffeineEnabled,
        completedSessions: completedSessions ?? this.completedSessions,
      );
}

class PomodoroNotifier extends Notifier<PomodoroState> {
  Timer? _ticker;

  @override
  PomodoroState build() {
    ref.onDispose(_stopTimer);
    return const PomodoroState();
  }

  void start() {
    if (state.isRunning) return;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    state = state.copyWith(isRunning: true);
  }

  void pause() {
    _stopTimer();
    state = state.copyWith(isRunning: false);
  }

  void reset({int minutes = 25, bool isBreak = false}) {
    _stopTimer();
    final secs = minutes * 60;
    state = state.copyWith(
      totalSeconds: secs,
      remainingSeconds: secs,
      isRunning: false,
      isBreak: isBreak,
    );
  }

  Future<void> toggleCaffeine() async {
    final next = !state.caffeineEnabled;
    await ref.read(desktopBridgeProvider).setCaffeine(next);
    state = state.copyWith(caffeineEnabled: next);
  }

  void _tick() {
    if (state.remainingSeconds <= 1) {
      _stopTimer();
      ref.read(chimePlayerProvider).playCompletionChime();
      final nextBreak = !state.isBreak;
      final nextSecs = (nextBreak ? 5 : 25) * 60;
      state = state.copyWith(
        isRunning: false,
        isBreak: nextBreak,
        totalSeconds: nextSecs,
        remainingSeconds: nextSecs,
        completedSessions:
            state.isBreak ? state.completedSessions : state.completedSessions + 1,
      );
      return;
    }
    state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
  }

  void _stopTimer() {
    _ticker?.cancel();
    _ticker = null;
  }
}

final pomodoroProvider = NotifierProvider<PomodoroNotifier, PomodoroState>(
  PomodoroNotifier.new,
);

class PomodoroModuleAdapter implements ModuleLifecycleAdapter {
  PomodoroModuleAdapter(this._ref)
      : _bridge = _ref.read(desktopBridgeProvider);

  final Ref _ref;
  final DesktopBridge _bridge;
  bool _loaded = false;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> onLoad() async {
    _loaded = true;
  }

  @override
  Future<void> onUnload() async {
    _loaded = false;
    if (_ref.mounted) {
      _ref.read(pomodoroProvider.notifier).pause();
    }
    await _bridge.setCaffeine(false);
  }
}

final pomodoroModuleAdapterProvider = Provider<PomodoroModuleAdapter>((ref) {
  return PomodoroModuleAdapter(ref);
});
