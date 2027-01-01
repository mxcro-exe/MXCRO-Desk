import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/mxcro_surfaces.dart';
import '../theme/mxcro_tokens.dart';

/// Shimmering skeleton card matching Double-Bezel layout geometry
/// (avoids generic circular loading spinners).
class MxcroSkeletonCard extends StatefulWidget {
  const MxcroSkeletonCard({
    super.key,
    this.height = 112,
    this.lines = 2,
  });

  final double height;
  final int lines;

  @override
  State<MxcroSkeletonCard> createState() => _MxcroSkeletonCardState();
}

class _MxcroSkeletonCardState extends State<MxcroSkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final base = tokens.isDark
        ? const Color(0xFF1F2330)
        : const Color(0xFFE4E7EE);
    final highlight = tokens.isDark
        ? const Color(0xFF2D3344)
        : const Color(0xFFF3F5F9);

    return MxcroDoubleBezelCard(
      enableCursorGlow: false,
      padding: const EdgeInsets.all(18),
      child: SizedBox(
        height: widget.height - 44,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final shift = _controller.value * 2.0 - 0.5;
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment(shift - 0.6, 0),
                  end: Alignment(shift + 0.6, 0),
                  colors: [base, highlight, base],
                  stops: const [0.1, 0.5, 0.9],
                ).createShader(bounds);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 140,
                    height: 14,
                    decoration: BoxDecoration(
                      color: base,
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < widget.lines; i++) ...[
                    Container(
                      width: i == widget.lines - 1 ? 200 : double.infinity,
                      height: 11,
                      decoration: BoxDecoration(
                        color: base,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    if (i < widget.lines - 1) const SizedBox(height: 7),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Composed Apple-style empty state with clear next step CTA.
class MxcroEmptyState extends StatelessWidget {
  const MxcroEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return MxcroDoubleBezelCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tokens.accentMuted,
            ),
            child: Icon(icon, size: 22, color: tokens.accent),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Text(
              message,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            MxcroPillButton(
              label: actionLabel!,
              onPressed: onAction,
              trailingIcon: LucideIcons300.arrowRight,
            ),
          ],
        ],
      ),
    );
  }
}

/// Inline contextual error banner with accessible contrast.
class MxcroInlineErrorBanner extends StatelessWidget {
  const MxcroInlineErrorBanner({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Retry',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: MxcroColors.danger.withValues(alpha: tokens.isDark ? 0.16 : 0.10),
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: MxcroColors.danger.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            const Icon(
              LucideIcons300.triangleAlert,
              size: 18,
              color: MxcroColors.danger,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.textPrimary,
                    ),
              ),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: Text(retryLabel),
              ),
          ],
        ),
      ),
    );
  }
}
