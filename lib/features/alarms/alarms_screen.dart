// lib/features/alarms/alarms_screen.dart
// Stage 3 Smart Alarms Screen — 6 bundled tones + custom audio picker,
// Gentle Ping vs Persistent Alarm, Anti-Snooze Challenge selector, OEM Wizard.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/alarm/alarm_engine.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/motion/mxcro_skeleton.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../core/utils/app_assets.dart';
import '../../core/utils/audio_file_picker.dart';
import '../../core/utils/chime_player.dart';
import '../../data/db/mxcro_database.dart';
import 'alarm_ringing_dialog.dart';
import 'alarms_notifier.dart';
import 'oem_wizard_sheet.dart';

class AlarmsScreen extends ConsumerStatefulWidget {
  const AlarmsScreen({super.key});

  @override
  ConsumerState<AlarmsScreen> createState() => _AlarmsScreenState();
}

class _AlarmsScreenState extends ConsumerState<AlarmsScreen> {
  final _titleCtrl = TextEditingController();
  DateTime _selectedTime = DateTime.now().add(const Duration(minutes: 5));
  String _alertMode = 'gentle_ping';
  String _ringtone = 'aurora_chime.wav';
  String _challenge = 'none';
  bool _previewPlaying = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickClockTime() async {
    final initial = TimeOfDay.fromDateTime(_selectedTime);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final now = DateTime.now();
    var target = DateTime(
      now.year,
      now.month,
      now.day,
      picked.hour,
      picked.minute,
    );
    if (target.isBefore(now)) {
      target = target.add(const Duration(days: 1));
    }
    setState(() => _selectedTime = target);
  }

  Future<void> _togglePreview() async {
    final player = ref.read(chimePlayerProvider);
    if (_previewPlaying) {
      await player.stop();
      if (mounted) setState(() => _previewPlaying = false);
      return;
    }
    setState(() => _previewPlaying = true);
    await player.previewAlarmTone(_ringtone, loop: false, volume: 0.75);
  }

  Future<void> _pickCustomAudio() async {
    final picked = await AudioFilePicker.pickAudioFile();
    if (picked == null || picked.isEmpty) return;
    setState(() => _ringtone = picked);
  }

  Future<void> _schedule() async {
    await ref.read(alarmsControllerProvider.notifier).scheduleCustom(
          title: _titleCtrl.text,
          fireAt: _selectedTime,
          alertMode: _alertMode,
          ringtonePath: _ringtone,
          challenge: _challenge,
        );
    _titleCtrl.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Alarm scheduled for ${_fmtTime(_selectedTime)}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _testFireNow() async {
    final event = AlarmEvent(
      alarmId: 'preview-alarm',
      title: _titleCtrl.text.trim().isEmpty
          ? 'Test Smart Alarm'
          : _titleCtrl.text.trim(),
      body: 'Anti-Snooze Challenge & Audio Check',
      alertMode: _alertMode,
      ringtonePath: _ringtone,
      challenge: _challenge,
    );
    ref
        .read(chimePlayerProvider)
        .previewAlarmTone(_ringtone, loop: _alertMode == 'persistent_alarm');
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlarmRingingDialog(event: event),
    );
    await ref.read(chimePlayerProvider).stop();
  }

  void _openOemWizard() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.tokens.surfaceElevated,
      isScrollControlled: true,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const OemWizardSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final strings = ref.watch(appStringsProvider);
    final alarmsAsync = ref.watch(alarmsListProvider);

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
          strings.alarmsTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: MxcroPillButton(
              label: 'OEM Check',
              compact: true,
              primary: false,
              leadingIcon: LucideIcons300.shieldCheck,
              onPressed: _openOemWizard,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.alarmsSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),

                // ── Alarm Composer ─────────────────────────────────────────
                MxcroDoubleBezelCard(
                  iridescentBorder: true,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _titleCtrl,
                        style: TextStyle(color: tokens.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Alarm title (e.g. XAU/USD NY Open)',
                          hintStyle: TextStyle(color: tokens.textMuted),
                          prefixIcon: Icon(LucideIcons300.alarmClock,
                              size: 18, color: tokens.accent),
                          border: InputBorder.none,
                        ),
                      ),
                      Divider(color: tokens.innerBorder),
                      const SizedBox(height: 12),

                      // Time presets
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _DelayChip(
                            label: '+10s Test',
                            onTap: () => setState(() => _selectedTime =
                                DateTime.now().add(const Duration(seconds: 10))),
                          ),
                          _DelayChip(
                            label: '+5m',
                            onTap: () => setState(() => _selectedTime =
                                DateTime.now().add(const Duration(minutes: 5))),
                          ),
                          _DelayChip(
                            label: '+15m',
                            onTap: () => setState(() => _selectedTime =
                                DateTime.now().add(const Duration(minutes: 15))),
                          ),
                          _DelayChip(
                            label: '+1h',
                            onTap: () => setState(() => _selectedTime =
                                DateTime.now().add(const Duration(hours: 1))),
                          ),
                          MxcroPillButton(
                            label: _fmtTime(_selectedTime),
                            compact: true,
                            primary: false,
                            leadingIcon: LucideIcons300.clock,
                            onPressed: _pickClockTime,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      Text(
                        'ALERT MODE',
                        style: MxcroTypography.mono(
                          color: tokens.textMuted,
                          fontSize: 10.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SelectChip(
                            label: strings.alertModeGentle,
                            selected: _alertMode == 'gentle_ping',
                            onTap: () =>
                                setState(() => _alertMode = 'gentle_ping'),
                          ),
                          _SelectChip(
                            label: strings.alertModePersistent,
                            selected: _alertMode == 'persistent_alarm',
                            onTap: () => setState(
                                () => _alertMode = 'persistent_alarm'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            'RINGTONE (6 BUNDLED + CUSTOM)',
                            style: MxcroTypography.mono(
                              color: tokens.textMuted,
                              fontSize: 10.5,
                            ),
                          ),
                          const Spacer(),
                          MxcroPillButton(
                            label: _previewPlaying ? 'Stop' : 'Preview',
                            compact: true,
                            primary: false,
                            leadingIcon: _previewPlaying
                                ? LucideIcons300.square
                                : LucideIcons300.volume2,
                            onPressed: _togglePreview,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (id, label, path) in MxcroAssets.alarmTones)
                            _SelectChip(
                              key: ValueKey('tone_$id'),
                              label: label,
                              selected:
                                  _ringtone == '$id.wav' || _ringtone == path,
                              onTap: () => setState(() => _ringtone = '$id.wav'),
                            ),
                          _SelectChip(
                            label: _ringtone.contains('\\') ||
                                    _ringtone.contains('/custom_tones/')
                                ? 'Custom: ${_ringtone.split(RegExp(r'[/\\]')).last}'
                                : strings.customToneBtn,
                            selected: _ringtone.contains('\\') ||
                                _ringtone.contains('/custom_tones/'),
                            onTap: _pickCustomAudio,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      Text(
                        'ANTI-SNOOZE CHALLENGE',
                        style: MxcroTypography.mono(
                          color: tokens.textMuted,
                          fontSize: 10.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SelectChip(
                            label: strings.challengeNone,
                            selected: _challenge == 'none',
                            onTap: () => setState(() => _challenge = 'none'),
                          ),
                          _SelectChip(
                            label: strings.challengeMath,
                            selected: _challenge == 'math',
                            onTap: () => setState(() => _challenge = 'math'),
                          ),
                          _SelectChip(
                            label: strings.challengePhrase,
                            selected: _challenge == 'phrase',
                            onTap: () => setState(() => _challenge = 'phrase'),
                          ),
                          _SelectChip(
                            label: strings.challengeShake,
                            selected: _challenge == 'shake',
                            onTap: () => setState(() => _challenge = 'shake'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          MxcroPillButton(
                            label: strings.scheduleAlarmBtn,
                            leadingIcon: LucideIcons300.alarmClockPlus,
                            onPressed: _schedule,
                          ),
                          MxcroPillButton(
                            label: strings.testAlarmBtn,
                            primary: false,
                            leadingIcon: LucideIcons300.bellRing,
                            onPressed: _testFireNow,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                Text('Scheduled & Recent Alarms',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),

                alarmsAsync.when(
                  loading: () => const MxcroSkeletonCard(height: 92, lines: 1),
                  error: (e, _) =>
                      MxcroInlineErrorBanner(message: 'Alarms error: $e'),
                  data: (alarms) {
                    if (alarms.isEmpty) {
                      return const MxcroEmptyState(
                        icon: LucideIcons300.bell,
                        title: 'No alarms scheduled',
                        message:
                            'Set a reminder above or type a due time in Tasks Quick-Add.',
                      );
                    }
                    return Column(
                      children: [
                        for (final a in alarms) ...[
                          _AlarmRowCard(alarm: a),
                          const SizedBox(height: 10),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _fmtTime(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final p = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $p';
  }
}

class _AlarmRowCard extends ConsumerWidget {
  const _AlarmRowCard({required this.alarm});

  final Alarm alarm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final dt = DateTime.fromMillisecondsSinceEpoch(alarm.fireAtMs);
    final stateLabel = switch (alarm.state) {
      1 => 'ARMED',
      2 => 'RINGING',
      3 => 'DONE',
      _ => 'DISMISSED',
    };
    final stateColor = switch (alarm.state) {
      1 => tokens.accent,
      2 => MxcroColors.danger,
      3 => MxcroColors.success,
      _ => tokens.textMuted,
    };

    return MxcroDoubleBezelCard(
      outerRadius: MxcroMetrics.compactOuterRadius,
      bezelInset: 3,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(LucideIcons300.bellRing, size: 18, color: stateColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alarm.title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(
                  '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} · ${alarm.alertMode} · challenge:${alarm.challenge}',
                  style: MxcroTypography.mono(
                    color: tokens.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: ShapeDecoration(
              color: stateColor.withValues(alpha: 0.14),
              shape: const StadiumBorder(),
            ),
            child: Text(
              stateLabel,
              style: MxcroTypography.mono(
                color: stateColor,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            icon: Icon(LucideIcons300.trash2,
                size: 16, color: tokens.textMuted),
            onPressed: () =>
                ref.read(alarmsControllerProvider.notifier).delete(alarm.id),
          ),
        ],
      ),
    );
  }
}

class _DelayChip extends StatelessWidget {
  const _DelayChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: ShapeDecoration(
          color: tokens.bezelOuter,
          shape: StadiumBorder(side: BorderSide(color: tokens.outerBorder)),
        ),
        child: Text(
          label,
          style: MxcroTypography.mono(color: tokens.textPrimary, fontSize: 11.5),
        ),
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  const _SelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: ShapeDecoration(
          color: selected ? tokens.accentMuted : tokens.bezelOuter,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? tokens.accent : tokens.outerBorder,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? tokens.accent : tokens.textSecondary,
          ),
        ),
      ),
    );
  }
}
