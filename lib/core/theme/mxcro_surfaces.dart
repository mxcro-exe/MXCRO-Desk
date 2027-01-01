import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'mxcro_tokens.dart';

/// Machined-hardware Double-Bezel ("Doppelrand") squircle card using
/// RoundedSuperellipseBorder, dual specular top-edge rim highlights, optional
/// desktop cursor-tracking radial border glow, and optional iridescent sweep border.
class MxcroDoubleBezelCard extends StatefulWidget {
  const MxcroDoubleBezelCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.outerRadius = MxcroMetrics.bezelOuterRadius,
    this.bezelInset = MxcroMetrics.bezelInset,
    this.iridescentBorder = false,
    this.enableCursorGlow = true,
    this.elevated = false,
    this.onTap,
    this.borderPulseProgress = 0.0,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double outerRadius;
  final double bezelInset;
  final bool iridescentBorder;
  final bool enableCursorGlow;
  final bool elevated;
  final VoidCallback? onTap;
  final double borderPulseProgress;

  @override
  State<MxcroDoubleBezelCard> createState() => _MxcroDoubleBezelCardState();
}

class _MxcroDoubleBezelCardState extends State<MxcroDoubleBezelCard>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<Offset?> _cursorLocal = ValueNotifier<Offset?>(null);
  final ValueNotifier<bool> _pressed = ValueNotifier<bool>(false);
  AnimationController? _iridescentController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncIridescentTicker();
  }

  @override
  void didUpdateWidget(covariant MxcroDoubleBezelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.iridescentBorder != widget.iridescentBorder) {
      _syncIridescentTicker();
    }
  }

  void _syncIridescentTicker() {
    final disableAnim = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.iridescentBorder && !disableAnim) {
      _iridescentController ??= AnimationController(
        vsync: this,
        duration: const Duration(seconds: 6),
      )..repeat();
    } else {
      _iridescentController?.dispose();
      _iridescentController = null;
    }
  }

  @override
  void dispose() {
    _iridescentController?.dispose();
    _cursorLocal.dispose();
    _pressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final innerRadius = math.max(8.0, widget.outerRadius - widget.bezelInset);
    final innerSurface =
        widget.elevated ? tokens.surfaceElevated : tokens.surface;

    Widget content = RepaintBoundary(
      child: ValueListenableBuilder<bool>(
        valueListenable: _pressed,
        builder: (context, isPressed, child) {
          return AnimatedScale(
            scale: isPressed && widget.onTap != null ? 0.985 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: const Cubic(0.32, 0.72, 0.0, 1.0),
            child: child,
          );
        },
        child: Stack(
          children: [
            // Outer machined bezel shell
            DecoratedBox(
              decoration: ShapeDecoration(
                color: tokens.bezelOuter,
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(widget.outerRadius),
                  side: BorderSide(
                    color: tokens.outerBorder,
                    width: 1,
                  ),
                ),
                shadows: [
                  BoxShadow(
                    color: tokens.ambientShadow,
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(widget.bezelInset),
                // Inner glass/machined core with top-edge specular rim
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(innerRadius),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: innerSurface,
                      shape: RoundedSuperellipseBorder(
                        borderRadius: BorderRadius.circular(innerRadius),
                        side: BorderSide(
                          color: tokens.innerBorder,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Stack(
                      children: [
                        // 1px Top-edge inner specular highlight
                        Positioned(
                          top: 0,
                          left: innerRadius * 0.4,
                          right: innerRadius * 0.4,
                          child: Container(
                            height: 1,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  tokens.specularHighlight,
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: widget.padding,
                          child: widget.child,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Animated iridescent SweepGradient border (pinned/focus cards only)
            if (widget.iridescentBorder && _iridescentController != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _iridescentController!,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _IridescentBorderPainter(
                          progress: _iridescentController!.value,
                          radius: widget.outerRadius,
                          accent: tokens.accent,
                          isDark: tokens.isDark,
                        ),
                      );
                    },
                  ),
                ),
              ),

            // Desktop cursor-tracking radial border illumination (zero tree rebuild)
            if (widget.enableCursorGlow)
              Positioned.fill(
                child: IgnorePointer(
                  child: ValueListenableBuilder<Offset?>(
                    valueListenable: _cursorLocal,
                    builder: (context, pos, _) {
                      if (pos == null) return const SizedBox.shrink();
                      return CustomPaint(
                        painter: _CursorGlowBorderPainter(
                          cursor: pos,
                          radius: widget.outerRadius,
                          accent: tokens.accent,
                        ),
                      );
                    },
                  ),
                ),
              ),

            // Optional luminous completion border pulse
            if (widget.borderPulseProgress > 0.0 &&
                widget.borderPulseProgress < 1.0)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _PulseBorderPainter(
                      progress: widget.borderPulseProgress,
                      radius: widget.outerRadius,
                      color: tokens.accent,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (widget.onTap != null) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _pressed.value = true,
        onTapUp: (_) => _pressed.value = false,
        onTapCancel: () => _pressed.value = false,
        onTap: widget.onTap,
        child: content,
      );
    }

    if (widget.enableCursorGlow) {
      content = MouseRegion(
        onHover: (event) => _cursorLocal.value = event.localPosition,
        onExit: (_) => _cursorLocal.value = null,
        child: content,
      );
    }

    return content;
  }
}

/// Multi-layered frosted glass surface strictly for floating toolbars,
/// Dynamic Island, Spotlight bars, and pinned overlays (never scrollable lists).
class MxcroGlassSurface extends StatelessWidget {
  const MxcroGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = MxcroMetrics.bezelOuterRadius,
    this.padding = EdgeInsets.zero,
    this.blurSigma = 22.0,
    this.borderColor,
    this.tintColor,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double blurSigma;
  final Color? borderColor;
  final Color? tintColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final disableBlur = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: BorderSide(
        color: borderColor ?? tokens.outerBorder,
        width: 1,
      ),
    );

    final inner = DecoratedBox(
      decoration: ShapeDecoration(
        color: disableBlur
            ? tokens.surfaceElevated
            : (tintColor ?? tokens.glassTint),
        shape: shape,
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: borderRadius * 0.45,
            right: borderRadius * 0.45,
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    tokens.specularHighlight,
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );

    if (disableBlur) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: inner,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: inner,
      ),
    );
  }
}

/// Tactile Apple-style capsule CTA button implementing WCAG-AA contrast
/// and the "Button-in-Button" nested trailing icon circle.
class MxcroPillButton extends StatefulWidget {
  const MxcroPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.primary = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool primary;
  final bool compact;

  @override
  State<MxcroPillButton> createState() => _MxcroPillButtonState();
}

class _MxcroPillButtonState extends State<MxcroPillButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bg = widget.primary
        ? (_hovered ? MxcroColors.accentBright : tokens.accent)
        : (_hovered ? tokens.surfaceElevated : tokens.surface);
    final fg = widget.primary ? Colors.white : tokens.textPrimary;
    final border = widget.primary ? Colors.transparent : tokens.outerBorder;
    final vPad = widget.compact ? 8.0 : 11.0;
    final hPad = widget.compact ? 14.0 : 18.0;

    return MouseRegion(
      cursor: widget.onPressed != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onPressed?.call();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: const Cubic(0.32, 0.72, 0.0, 1.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.only(
              left: hPad,
              right: widget.trailingIcon != null ? 8 : hPad,
              top: vPad,
              bottom: vPad,
            ),
            decoration: ShapeDecoration(
              color: bg,
              shape: StadiumBorder(
                side: BorderSide(color: border, width: 1),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.leadingIcon != null) ...[
                  Icon(widget.leadingIcon, size: 16, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontFamilyFallback: const ['NotoSansTamil'],
                      fontSize: widget.compact ? 12.5 : 13.5,
                      fontWeight: FontWeight.w600,
                      color: fg,
                      height: 1.35,
                    ),
                  ),
                ),
                if (widget.trailingIcon != null) ...[
                  const SizedBox(width: 10),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 26,
                    height: 26,
                    transform: _hovered
                        ? Matrix4.translationValues(1.5, -0.5, 0)
                        : Matrix4.identity(),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.primary
                          ? Colors.white.withValues(alpha: 0.22)
                          : tokens.accentMuted,
                    ),
                    child: Icon(
                      widget.trailingIcon,
                      size: 14,
                      color: widget.primary ? Colors.white : tokens.accent,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IridescentBorderPainter extends CustomPainter {
  const _IridescentBorderPainter({
    required this.progress,
    required this.radius,
    required this.accent,
    required this.isDark,
  });

  final double progress;
  final double radius;
  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.75),
      Radius.circular(radius),
    );
    final sweep = SweepGradient(
      transform: GradientRotation(progress * math.pi * 2),
      colors: [
        accent.withValues(alpha: 0.05),
        accent.withValues(alpha: 0.72),
        Colors.white.withValues(alpha: isDark ? 0.50 : 0.85),
        const Color(0xFF38BDF8).withValues(alpha: 0.55),
        accent.withValues(alpha: 0.05),
      ],
      stops: const [0.0, 0.22, 0.36, 0.52, 1.0],
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = sweep.createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _IridescentBorderPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accent != accent;
}

class _CursorGlowBorderPainter extends CustomPainter {
  const _CursorGlowBorderPainter({
    required this.cursor,
    required this.radius,
    required this.accent,
  });

  final Offset cursor;
  final double radius;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.75),
      Radius.circular(radius),
    );
    final alignment = Alignment(
      (cursor.dx / math.max(1.0, size.width)) * 2 - 1,
      (cursor.dy / math.max(1.0, size.height)) * 2 - 1,
    );
    final shader = RadialGradient(
      center: alignment,
      radius: 0.65,
      colors: [
        accent.withValues(alpha: 0.65),
        Colors.white.withValues(alpha: 0.22),
        Colors.transparent,
      ],
      stops: const [0.0, 0.35, 1.0],
    ).createShader(rect);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = shader;
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _CursorGlowBorderPainter oldDelegate) =>
      oldDelegate.cursor != cursor;
}

class _PulseBorderPainter extends CustomPainter {
  const _PulseBorderPainter({
    required this.progress,
    required this.radius,
    required this.color,
  });

  final double progress;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = math.sin(progress * math.pi).clamp(0.0, 1.0);
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = color.withValues(alpha: alpha * 0.85);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _PulseBorderPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
