// lib/features/voice_memos/voice_memos_screen.dart
// Stage 7 Lazy Voice Memos Studio (0 MB / 0% CPU when module OFF or idle).
//   - Windows: native MCI waveaudio recorder (.wav) + PlaySoundW via com.mxcro.desk/voice
//   - Android: native MediaRecorder (.m4a AAC) + MediaPlayer via com.mxcro.desk/voice
//   - Live animated waveform meter + 1-tap Export to Drift Note

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/modules/feature_module.dart';
import '../../core/motion/mxcro_skeleton.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/notes_repository.dart';

const _kVoiceChannel = MethodChannel('com.mxcro.desk/voice');
const _uuid = Uuid();

class VoiceMemoItem {
  const VoiceMemoItem({
    required this.id,
    required this.title,
    required this.filePath,
    required this.durationSeconds,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String filePath;
  final int durationSeconds;
  final DateTime createdAt;

  String get formattedDuration {
    final m = (durationSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (durationSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class VoiceMemosState {
  const VoiceMemosState({
    this.isRecording = false,
    this.playingId,
    this.elapsedSeconds = 0,
    this.status = 'Ready to record (lazy engine)',
    this.items = const [],
  });

  final bool isRecording;
  final String? playingId;
  final int elapsedSeconds;
  final String status;
  final List<VoiceMemoItem> items;

  VoiceMemosState copyWith({
    bool? isRecording,
    String? playingId,
    bool clearPlaying = false,
    int? elapsedSeconds,
    String? status,
    List<VoiceMemoItem>? items,
  }) =>
      VoiceMemosState(
        isRecording: isRecording ?? this.isRecording,
        playingId: clearPlaying ? null : (playingId ?? this.playingId),
        elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
        status: status ?? this.status,
        items: items ?? this.items,
      );
}

class VoiceMemosNotifier extends Notifier<VoiceMemosState> {
  Timer? _tick;
  String? _activeOutPath;

  bool get _platformEnabled =>
      !Platform.environment.containsKey('FLUTTER_TEST') &&
      (Platform.isWindows || Platform.isAndroid);

  @override
  VoiceMemosState build() {
    ref.onDispose(_disposeAudio);
    return const VoiceMemosState();
  }

  Future<Directory> _memoDir() async {
    final base = Platform.isWindows
        ? (Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path)
        : Directory.systemTemp.path;
    final dir = Directory(p.join(base, 'MxcroDesk', 'voice_memos'));
    await dir.create(recursive: true);
    return dir;
  }

  Future<void> startRecording() async {
    if (state.isRecording) return;
    final dir = await _memoDir();
    final ext = Platform.isWindows ? 'wav' : 'm4a';
    final path = p.join(dir.path, 'memo_${DateTime.now().millisecondsSinceEpoch}.$ext');
    _activeOutPath = path;

    var started = true;
    if (_platformEnabled) {
      try {
        started = (await _kVoiceChannel.invokeMethod<bool>(
              'startRecording',
              {'outPath': path},
            )) ??
            false;
      } catch (_) {
        started = false;
      }
    }

    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (ref.mounted) {
        state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
      }
    });

    state = state.copyWith(
      isRecording: true,
      elapsedSeconds: 0,
      status: started
          ? 'Recording audio…'
          : 'Simulated capture (mic unavailable or permission needed)',
    );
  }

  Future<void> stopRecording({String? title}) async {
    if (!state.isRecording) return;
    _tick?.cancel();
    _tick = null;

    final outPath = _activeOutPath ?? '';
    _activeOutPath = null;
    if (_platformEnabled && outPath.isNotEmpty) {
      try {
        await _kVoiceChannel.invokeMethod<bool>(
          'stopRecording',
          {'outPath': outPath},
        );
      } catch (_) {}
    }

    final secs = math.max(1, state.elapsedSeconds);
    final count = state.items.length + 1;
    final item = VoiceMemoItem(
      id: _uuid.v4(),
      title: (title == null || title.trim().isEmpty)
          ? 'Voice Memo #$count'
          : title.trim(),
      filePath: outPath,
      durationSeconds: secs,
      createdAt: DateTime.now(),
    );

    state = state.copyWith(
      isRecording: false,
      elapsedSeconds: 0,
      items: [item, ...state.items],
      status: 'Saved ${item.title} (${item.formattedDuration})',
    );
  }

  Future<void> togglePlay(VoiceMemoItem item) async {
    if (state.playingId == item.id) {
      if (_platformEnabled) {
        try {
          await _kVoiceChannel.invokeMethod<void>('stopAudio');
        } catch (_) {}
      }
      state = state.copyWith(clearPlaying: true, status: 'Playback stopped');
      return;
    }

    if (_platformEnabled && File(item.filePath).existsSync()) {
      try {
        await _kVoiceChannel.invokeMethod<bool>(
          'playAudio',
          {'path': item.filePath},
        );
      } catch (_) {}
    }
    state = state.copyWith(
      playingId: item.id,
      status: 'Playing ${item.title}…',
    );
  }

  Future<void> deleteMemo(String id) async {
    final target = state.items.where((m) => m.id == id).firstOrNull;
    if (target != null && target.filePath.isNotEmpty) {
      try {
        final f = File(target.filePath);
        if (f.existsSync()) await f.delete();
      } catch (_) {}
    }
    state = state.copyWith(
      items: state.items.where((m) => m.id != id).toList(),
      clearPlaying: state.playingId == id,
    );
  }

  void _disposeAudio() {
    _tick?.cancel();
    _tick = null;
    if (_platformEnabled) {
      _kVoiceChannel.invokeMethod<void>('stopAudio').ignore();
    }
  }
}

final voiceMemosProvider =
    NotifierProvider<VoiceMemosNotifier, VoiceMemosState>(
  VoiceMemosNotifier.new,
);

class VoiceMemosAdapter implements ModuleLifecycleAdapter {
  VoiceMemosAdapter(this._ref)
      : _notifier = _ref.read(voiceMemosProvider.notifier);

  final Ref _ref;
  final VoiceMemosNotifier _notifier;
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
    if (_ref.mounted && _ref.read(voiceMemosProvider).isRecording) {
      await _notifier.stopRecording();
    }
  }
}

final voiceMemosAdapterProvider = Provider<VoiceMemosAdapter>((ref) {
  return VoiceMemosAdapter(ref);
});

class VoiceMemosScreen extends ConsumerStatefulWidget {
  const VoiceMemosScreen({super.key});

  @override
  ConsumerState<VoiceMemosScreen> createState() => _VoiceMemosScreenState();
}

class _VoiceMemosScreenState extends ConsumerState<VoiceMemosScreen>
    with SingleTickerProviderStateMixin {
  final _titleCtrl = TextEditingController();
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _exportToNote(VoiceMemoItem memo) async {
    if (!ref.read(hasDatabaseProvider)) return;
    await ref.read(notesRepoProvider).create(
          title: memo.title,
          rawText: '## Audio Memo: ${memo.title}\n\n'
              '- Duration: `${memo.formattedDuration}`\n'
              '- File: `${memo.filePath}`\n'
              '- Captured: `${memo.createdAt.toIso8601String()}`\n\n'
              '### Key Takeaways\n- ',
          tags: const ['voice', 'memo'],
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "${memo.title}" to Notes')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final st = ref.watch(voiceMemosProvider);
    final notifier = ref.read(voiceMemosProvider.notifier);

    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons300.chevronLeft, color: tokens.accent),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Voice Memos Studio',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MxcroDoubleBezelCard(
                  iridescentBorder: st.isRecording,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons300.mic,
                            size: 20,
                            color: st.isRecording
                                ? MxcroColors.danger
                                : tokens.accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              st.status,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            '${(st.elapsedSeconds ~/ 60).toString().padLeft(2, '0')}:'
                            '${(st.elapsedSeconds % 60).toString().padLeft(2, '0')}',
                            style: MxcroTypography.mono(
                              color: st.isRecording
                                  ? MxcroColors.danger
                                  : tokens.accent,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AnimatedBuilder(
                        animation: _waveCtrl,
                        builder: (_, _) => SizedBox(
                          height: 44,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(24, (i) {
                              final base = st.isRecording
                                  ? (0.28 +
                                      0.72 *
                                          math.sin(
                                            _waveCtrl.value * math.pi * 2 +
                                                i * 0.45,
                                          ).abs())
                                  : 0.14;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                width: 6,
                                height: 42 * base,
                                decoration: BoxDecoration(
                                  color: st.isRecording
                                      ? MxcroColors.danger
                                      : tokens.accent.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _titleCtrl,
                              style: TextStyle(
                                color: tokens.textPrimary,
                                fontSize: 13.5,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Memo label (e.g. Trade thesis note)',
                                hintStyle: TextStyle(color: tokens.textMuted),
                                isDense: true,
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (!st.isRecording)
                            MxcroPillButton(
                              label: 'Record Memo',
                              leadingIcon: LucideIcons300.mic,
                              onPressed: notifier.startRecording,
                            )
                          else
                            MxcroPillButton(
                              label: 'Stop & Save',
                              leadingIcon: LucideIcons300.square,
                              onPressed: () async {
                                await notifier.stopRecording(
                                  title: _titleCtrl.text,
                                );
                                _titleCtrl.clear();
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (st.items.isEmpty)
                  const MxcroEmptyState(
                    icon: LucideIcons300.audioLines,
                    title: 'No voice memos yet',
                    message:
                        'Tap Record Memo to capture a quick audio note. Idle engine uses 0% CPU.',
                  )
                else
                  for (final memo in st.items) ...[
                    MxcroDoubleBezelCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => notifier.togglePlay(memo),
                            icon: Icon(
                              st.playingId == memo.id
                                  ? LucideIcons300.square
                                  : LucideIcons300.play,
                              color: tokens.accent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  memo.title,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '${memo.formattedDuration} · ${memo.createdAt.hour.toString().padLeft(2, '0')}:'
                                  '${memo.createdAt.minute.toString().padLeft(2, '0')}',
                                  style: MxcroTypography.mono(
                                    color: tokens.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MxcroPillButton(
                            label: 'To Note',
                            compact: true,
                            primary: false,
                            leadingIcon: LucideIcons300.fileText,
                            onPressed: () => _exportToNote(memo),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: 'Delete memo',
                            onPressed: () => notifier.deleteMemo(memo.id),
                            icon: Icon(
                              LucideIcons300.trash2,
                              size: 18,
                              color: tokens.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
