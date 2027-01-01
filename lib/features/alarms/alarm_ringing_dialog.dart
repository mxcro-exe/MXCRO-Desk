// lib/features/alarms/alarm_ringing_dialog.dart
// Full-screen / modal Apple-glass alarm ringing sheet with Anti-Snooze Challenge gate.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/alarm/alarm_engine.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import 'alarms_notifier.dart';

class AlarmRingingDialog extends ConsumerStatefulWidget {
  const AlarmRingingDialog({super.key, required this.event});

  final AlarmEvent event;

  @override
  ConsumerState<AlarmRingingDialog> createState() => _AlarmRingingDialogState();
}

class _AlarmRingingDialogState extends ConsumerState<AlarmRingingDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final AntiSnoozeChallenge _challenge;
  final _answerCtrl = TextEditingController();
  int _shakeTaps = 0;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _challenge = AntiSnoozeGenerator.create(widget.event.challenge);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _answerCtrl.dispose();
    super.dispose();
  }

  bool get _challengeSolved =>
      _challenge.verifyAnswer(_answerCtrl.text, shakeCount: _shakeTaps);

  Future<void> _onMarkDone() async {
    if (!_challengeSolved) {
      HapticFeedback.heavyImpact();
      setState(() => _errorText = 'Solve the anti-snooze challenge first.');
      return;
    }
    await ref.read(alarmsControllerProvider.notifier).markDone(
          widget.event.alarmId,
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _onSnooze(Duration duration) async {
    if (_challenge.kind != 'none' && !_challengeSolved) {
      HapticFeedback.heavyImpact();
      setState(() => _errorText = 'Complete challenge before snoozing.');
      return;
    }
    await ref
        .read(alarmsControllerProvider.notifier)
        .snooze(widget.event.alarmId, duration);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final strings = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final isPersistent = widget.event.alertMode == 'persistent_alarm';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: MxcroDoubleBezelCard(
          iridescentBorder: true,
          elevated: true,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated ringing halo
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (context, child) {
                  final scale = 1.0 + _pulseCtrl.value * 0.12;
                  return Transform.scale(scale: scale, child: child);
                },
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (isPersistent ? MxcroColors.danger : tokens.accent)
                        .withValues(alpha: 0.16),
                    border: Border.all(
                      color: isPersistent ? MxcroColors.danger : tokens.accent,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    LucideIcons300.bellRing,
                    size: 28,
                    color: isPersistent ? MxcroColors.danger : tokens.accent,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                strings.alarmFiredTitle.toUpperCase(),
                style: MxcroTypography.mono(
                  color: isPersistent ? MxcroColors.danger : tokens.accent,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.event.title,
                style: textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              if (widget.event.body.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  widget.event.body,
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: ShapeDecoration(
                  color: tokens.bezelOuter,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  widget.event.ringtonePath.split(RegExp(r'[/\\]')).last,
                  style: MxcroTypography.mono(
                    color: tokens.textMuted,
                    fontSize: 11,
                  ),
                ),
              ),

              if (_challenge.kind != 'none') ...[
                const SizedBox(height: 20),
                _ChallengeGate(
                  challenge: _challenge,
                  controller: _answerCtrl,
                  shakeTaps: _shakeTaps,
                  onChanged: (_) => setState(() => _errorText = null),
                  onShakeTap: () {
                    HapticFeedback.lightImpact();
                    setState(() {
                      _shakeTaps++;
                      _errorText = null;
                    });
                  },
                ),
              ],

              if (_errorText != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorText!,
                  style: const TextStyle(
                    color: MxcroColors.danger,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              const SizedBox(height: 22),

              // Primary Done CTA
              SizedBox(
                width: double.infinity,
                child: MxcroPillButton(
                  label: strings.markDone,
                  leadingIcon: LucideIcons300.check,
                  onPressed: _onMarkDone,
                ),
              ),
              const SizedBox(height: 12),

              // Snooze row
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  MxcroPillButton(
                    label: strings.snooze5m,
                    primary: false,
                    compact: true,
                    onPressed: () => _onSnooze(const Duration(minutes: 5)),
                  ),
                  MxcroPillButton(
                    label: strings.snooze15m,
                    primary: false,
                    compact: true,
                    onPressed: () => _onSnooze(const Duration(minutes: 15)),
                  ),
                  MxcroPillButton(
                    label: strings.snooze1h,
                    primary: false,
                    compact: true,
                    onPressed: () => _onSnooze(const Duration(hours: 1)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChallengeGate extends StatelessWidget {
  const _ChallengeGate({
    required this.challenge,
    required this.controller,
    required this.shakeTaps,
    required this.onChanged,
    required this.onShakeTap,
  });

  final AntiSnoozeChallenge challenge;
  final TextEditingController controller;
  final int shakeTaps;
  final ValueChanged<String> onChanged;
  final VoidCallback onShakeTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final solved =
        challenge.verifyAnswer(controller.text, shakeCount: shakeTaps);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tokens.bezelOuter,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: solved ? MxcroColors.success : tokens.outerBorder,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  solved ? LucideIcons300.shieldCheck : LucideIcons300.lock,
                  size: 15,
                  color: solved ? MxcroColors.success : tokens.accent,
                ),
                const SizedBox(width: 6),
                Text(
                  'ANTI-SNOOZE CHALLENGE',
                  style: MxcroTypography.mono(
                    color: solved ? MxcroColors.success : tokens.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              challenge.prompt,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            if (challenge.kind == 'shake') ...[
              LinearProgressIndicator(
                value: (shakeTaps / challenge.targetTaps).clamp(0.0, 1.0),
                minHeight: 8,
                borderRadius: BorderRadius.circular(999),
                backgroundColor: tokens.innerBorder,
                valueColor: AlwaysStoppedAnimation<Color>(
                  solved ? MxcroColors.success : tokens.accent,
                ),
              ),
              const SizedBox(height: 10),
              MxcroPillButton(
                label: solved
                    ? 'Unlocked ($shakeTaps/${challenge.targetTaps})'
                    : 'Tap Energy Pad ($shakeTaps/${challenge.targetTaps})',
                compact: true,
                primary: !solved,
                leadingIcon: LucideIcons300.zap,
                onPressed: solved ? null : onShakeTap,
              ),
            ] else
              TextField(
                controller: controller,
                onChanged: onChanged,
                textAlign: TextAlign.center,
                keyboardType: challenge.kind == 'math'
                    ? TextInputType.number
                    : TextInputType.text,
                style: MxcroTypography.mono(
                  color: tokens.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  hintText: challenge.kind == 'math'
                      ? 'Enter answer'
                      : 'Type phrase above',
                  hintStyle: TextStyle(color: tokens.textMuted, fontSize: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: tokens.innerBorder),
                  ),
                  isDense: true,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
