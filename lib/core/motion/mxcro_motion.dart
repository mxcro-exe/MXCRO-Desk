import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/mxcro_surfaces.dart';
import '../theme/mxcro_theme.dart';
import '../theme/mxcro_tokens.dart';

/// Critically damped and snappy Apple-style spring curves.
abstract final class MxcroSprings {
  static const SpringDescription snappy = SpringDescription(
    mass: 1.0,
    stiffness: 320.0,
    damping: 26.0,
  );

  static const SpringDescription pillMorph = SpringDescription(
    mass: 1.0,
    stiffness: 260.0,
    damping: 22.0,
  );

  static const Cubic appleEase = Cubic(0.32, 0.72, 0.0, 1.0);
}

/// Signature Checkbox Celebration widget:
/// 1) Spring-drawn checkmark stroke
/// 2) Smooth horizontal strikethrough sweep
/// 3) Luminous border pulse
/// 4) Micro-particle sparkle burst (8 particles)
/// 5) Haptic feedback + optional completion audio chime callback
class SignatureCheckboxTile extends StatefulWidget {
  const SignatureCheckboxTile({
    super.key,
    required this.title,
    required this.checked,
    required this.onToggle,
    this.subtitle,
    this.tag,
    this.onPlayChime,
  });

  final String title;
  final bool checked;
  final ValueChanged<bool> onToggle;
  final String? subtitle;
  final String? tag;
  final VoidCallback? onPlayChime;

  @override
  State<SignatureCheckboxTile> createState() => _SignatureCheckboxTileState();
}

class _SignatureCheckboxTileState extends State<SignatureCheckboxTile>
    with TickerProviderStateMixin {
  late final AnimationController _checkController;
  late final AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      value: widget.checked ? 1.0 : 0.0,
    );
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 580),
    );
  }

  @override
  void didUpdateWidget(covariant SignatureCheckboxTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.checked != widget.checked) {
      if (widget.checked) {
        _triggerCelebration();
      } else {
        _checkController.animateBack(
          0.0,
          duration: const Duration(milliseconds: 220),
          curve: MxcroSprings.appleEase,
        );
      }
    }
  }

  void _triggerCelebration() {
    final sim = SpringSimulation(
      MxcroSprings.snappy,
      _checkController.value,
      1.0,
      2.4,
    );
    _checkController.animateWith(sim);
    _sparkleController.forward(from: 0.0);
    HapticFeedback.mediumImpact();
    widget.onPlayChime?.call();
  }

  @override
  void dispose() {
    _checkController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedBuilder(
      animation: Listenable.merge([_checkController, _sparkleController]),
      builder: (context, _) {
        final checkT = _checkController.value.clamp(0.0, 1.0);
        final pulseT = _sparkleController.isAnimating
            ? _sparkleController.value
            : 0.0;

        return MxcroDoubleBezelCard(
          outerRadius: MxcroMetrics.compactOuterRadius,
          bezelInset: 3,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          borderPulseProgress: pulseT,
          onTap: () => widget.onToggle(!widget.checked),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                height: 34,
                child: CustomPaint(
                  painter: _CheckboxSparklePainter(
                    checkProgress: checkT,
                    sparkleProgress: pulseT,
                    accent: tokens.accent,
                    borderColor: tokens.outerBorder,
                    surfaceColor: tokens.bezelOuter,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AnimatedStrikethroughText(
                      text: widget.title,
                      progress: checkT,
                      style: textTheme.titleMedium!.copyWith(
                        color: Color.lerp(
                          tokens.textPrimary,
                          tokens.textMuted,
                          checkT,
                        ),
                      ),
                      strikeColor: tokens.accent.withValues(alpha: 0.85),
                    ),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle!,
                        style: textTheme.labelMedium?.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.tag != null) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: ShapeDecoration(
                    color: tokens.accentMuted,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    widget.tag!,
                    style: MxcroTypography.mono(
                      color: tokens.accent,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AnimatedStrikethroughText extends StatelessWidget {
  const _AnimatedStrikethroughText({
    required this.text,
    required this.progress,
    required this.style,
    required this.strikeColor,
  });

  final String text;
  final double progress;
  final TextStyle style;
  final Color strikeColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _StrikeLinePainter(
        progress: progress,
        color: strikeColor,
      ),
      child: Text(
        text,
        style: style,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _StrikeLinePainter extends CustomPainter {
  const _StrikeLinePainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.02) return;
    final y = size.height * 0.52;
    final endX = size.width * progress.clamp(0.0, 1.0);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, y), Offset(endX, y), paint);
  }

  @override
  bool shouldRepaint(covariant _StrikeLinePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _CheckboxSparklePainter extends CustomPainter {
  const _CheckboxSparklePainter({
    required this.checkProgress,
    required this.sparkleProgress,
    required this.accent,
    required this.borderColor,
    required this.surfaceColor,
  });

  final double checkProgress;
  final double sparkleProgress;
  final Color accent;
  final Color borderColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const boxSize = 22.0;
    final boxRect = Rect.fromCenter(
      center: center,
      width: boxSize,
      height: boxSize,
    );
    final rrect = RRect.fromRectAndRadius(boxRect, const Radius.circular(7));

    // Fill interpolates smoothly toward Electric Cobalt
    final fillPaint = Paint()
      ..color = Color.lerp(surfaceColor, accent, checkProgress)!;
    canvas.drawRRect(rrect, fillPaint);

    // Outer squircle border
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Color.lerp(borderColor, accent, checkProgress)!;
    canvas.drawRRect(rrect, strokePaint);

    // Spring-drawn checkmark stroke
    if (checkProgress > 0.05) {
      final path = Path()
        ..moveTo(center.dx - 5.2, center.dy + 0.4)
        ..lineTo(center.dx - 1.4, center.dy + 4.1)
        ..lineTo(center.dx + 5.6, center.dy - 3.9);
      for (final metric in path.computeMetrics()) {
        final extract = metric.extractPath(
          0,
          metric.length * checkProgress.clamp(0.0, 1.0),
        );
        final checkPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white;
        canvas.drawPath(extract, checkPaint);
      }
    }

    // 8 radiating sparkle micro-particles
    if (sparkleProgress > 0.0 && sparkleProgress < 1.0) {
      final eased = Curves.easeOutCubic.transform(sparkleProgress);
      final alpha = (1.0 - sparkleProgress).clamp(0.0, 1.0);
      const count = 8;
      for (var i = 0; i < count; i++) {
        final angle = (i / count) * math.pi * 2 + (math.pi / 8);
        final dist = 10.0 + eased * 13.0;
        final radius = (2.4 * (1.0 - eased * 0.7)).clamp(0.6, 2.4);
        final pos = Offset(
          center.dx + math.cos(angle) * dist,
          center.dy + math.sin(angle) * dist,
        );
        final p = Paint()
          ..color = (i.isEven ? accent : MxcroColors.accentBright)
              .withValues(alpha: alpha * 0.92);
        canvas.drawCircle(pos, radius, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CheckboxSparklePainter oldDelegate) =>
      oldDelegate.checkProgress != checkProgress ||
      oldDelegate.sparkleProgress != sparkleProgress;
}

/// Live Activity states rendered in the top-center Dynamic Island pill.
enum DynamicIslandActivityKind {
  idle,
  pomodoro,
  alarmCountdown,
  lanTransfer,
  syncPulse,
}

class DynamicIslandActivity {
  const DynamicIslandActivity({
    required this.kind,
    required this.title,
    required this.metric,
    this.progress,
  });

  final DynamicIslandActivityKind kind;
  final String title;
  final String metric;
  final double? progress;
}

/// Top-Center Dynamic Island / Live Activity pill that morphs with Apple spring
/// physics to show Pomodoro timers, alarm countdowns, LAN transfers, or sync state.
class MxcroDynamicIsland extends StatefulWidget {
  const MxcroDynamicIsland({
    super.key,
    required this.activity,
    this.onTap,
  });

  final DynamicIslandActivity activity;
  final VoidCallback? onTap;

  @override
  State<MxcroDynamicIsland> createState() => _MxcroDynamicIslandState();
}

class _MxcroDynamicIslandState extends State<MxcroDynamicIsland> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isActive = widget.activity.kind != DynamicIslandActivityKind.idle;
    final targetWidth = _expanded ? 344.0 : (isActive ? 256.0 : 212.0);
    final targetHeight = _expanded ? 64.0 : 40.0;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _expanded = !_expanded);
        widget.onTap?.call();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 360),
        curve: MxcroSprings.appleEase,
        width: targetWidth,
        height: targetHeight,
        child: MxcroGlassSurface(
          borderRadius: _expanded ? 24 : 999,
          blurSigma: 26,
          tintColor: tokens.isDark
              ? const Color(0xD90E1015)
              : const Color(0xE8FFFFFF),
          borderColor: isActive
              ? tokens.accent.withValues(alpha: 0.48)
              : tokens.outerBorder,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? tokens.accentMuted : tokens.bezelOuter,
                ),
                child: Icon(
                  _iconFor(widget.activity.kind),
                  size: 13,
                  color: isActive ? tokens.accent : tokens.textSecondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.activity.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontFamilyFallback: const ['NotoSansTamil'],
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: tokens.textPrimary,
                        height: 1.25,
                      ),
                    ),
                    if (_expanded && widget.activity.progress != null) ...[
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: widget.activity.progress!.clamp(0.0, 1.0),
                          minHeight: 3.5,
                          backgroundColor: tokens.innerBorder,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            tokens.accent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                widget.activity.metric,
                style: MxcroTypography.mono(
                  color: isActive ? tokens.accent : tokens.textMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(DynamicIslandActivityKind kind) {
    switch (kind) {
      case DynamicIslandActivityKind.idle:
        return LucideIcons300.sparkle;
      case DynamicIslandActivityKind.pomodoro:
        return LucideIcons300.timer;
      case DynamicIslandActivityKind.alarmCountdown:
        return LucideIcons300.bellRing;
      case DynamicIslandActivityKind.lanTransfer:
        return LucideIcons300.wifi;
      case DynamicIslandActivityKind.syncPulse:
        return LucideIcons300.refreshCw;
    }
  }
}
