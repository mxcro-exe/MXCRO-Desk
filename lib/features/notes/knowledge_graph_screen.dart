// lib/features/notes/knowledge_graph_screen.dart
// Visual Knowledge Graph of Notes & [[Wiki-Links]] (gated by FeatureModuleId.knowledgeGraph).

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/motion/mxcro_skeleton.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import 'knowledge_utils.dart';
import 'note_editor_screen.dart';
import 'notes_notifier.dart';

class KnowledgeGraphScreen extends ConsumerWidget {
  const KnowledgeGraphScreen({super.key});

  Future<void> _openNode(
    BuildContext context,
    WidgetRef ref,
    String noteId,
  ) async {
    ref.read(activeNoteIdProvider.notifier).select(noteId);
    await ref.read(noteEditorProvider.notifier).openNote(noteId);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NoteEditorScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final strings = ref.watch(appStringsProvider);
    final notesAsync = ref.watch(notesProvider);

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
          strings.knowledgeGraphTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: notesAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(20),
          child: MxcroSkeletonCard(height: 220),
        ),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(20),
          child: MxcroInlineErrorBanner(message: 'Graph error: $e'),
        ),
        data: (notes) {
          if (notes.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: MxcroEmptyState(
                  icon: LucideIcons300.network,
                  title: 'Knowledge Graph is empty',
                  message:
                      'Create notes and connect them using [[Wiki-Links]] to visualize relationships.',
                ),
              ),
            );
          }

          final graph = KnowledgeUtils.buildKnowledgeGraph(notes);
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                MxcroDoubleBezelCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  outerRadius: 16,
                  bezelInset: 2,
                  child: Row(
                    children: [
                      Icon(LucideIcons300.network,
                          size: 16, color: tokens.accent),
                      const SizedBox(width: 8),
                      Text(
                        '${graph.nodes.length} Notes · ${graph.edges.length} Wiki-Links',
                        style: MxcroTypography.mono(
                          color: tokens.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Tap any node to open',
                        style: MxcroTypography.mono(
                          color: tokens.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: MxcroDoubleBezelCard(
                    padding: EdgeInsets.zero,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final size = Size(
                          constraints.maxWidth,
                          constraints.maxHeight,
                        );
                        return InteractiveViewer(
                          minScale: 0.7,
                          maxScale: 2.5,
                          child: SizedBox(
                            width: size.width,
                            height: size.height,
                            child: Stack(
                              children: [
                                CustomPaint(
                                  size: size,
                                  painter: _GraphEdgePainter(
                                    graph: graph,
                                    accent: tokens.accent,
                                    edgeColor: tokens.outerBorder,
                                  ),
                                ),
                                for (final node in graph.nodes)
                                  Positioned(
                                    left: (node.x * size.width - 54)
                                        .clamp(8.0, math.max(8.0, size.width - 116)),
                                    top: (node.y * size.height - 20)
                                        .clamp(8.0, math.max(8.0, size.height - 50)),
                                    child: GestureDetector(
                                      onTap: () =>
                                          _openNode(context, ref, node.note.id),
                                      child: _GraphNodePill(node: node),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GraphNodePill extends StatelessWidget {
  const _GraphNodePill({required this.node});

  final GraphNode node;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final linked = node.linkDegree > 0;
    return Container(
      constraints: const BoxConstraints(maxWidth: 132),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: ShapeDecoration(
        color: linked ? tokens.accentMuted : tokens.surfaceElevated,
        shape: StadiumBorder(
          side: BorderSide(
            color: linked ? tokens.accent : tokens.outerBorder,
            width: linked ? 1.4 : 1.0,
          ),
        ),
        shadows: [
          BoxShadow(
            color: tokens.ambientShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: linked ? tokens.accent : tokens.textMuted,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              node.note.title.isEmpty ? 'Untitled' : node.note.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: tokens.textPrimary,
                fontSize: 11.5,
                fontWeight: linked ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GraphEdgePainter extends CustomPainter {
  const _GraphEdgePainter({
    required this.graph,
    required this.accent,
    required this.edgeColor,
  });

  final KnowledgeGraphData graph;
  final Color accent;
  final Color edgeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final nodeMap = {for (final n in graph.nodes) n.note.id: n};
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = accent.withValues(alpha: 0.45);

    for (final edge in graph.edges) {
      final a = nodeMap[edge.fromId];
      final b = nodeMap[edge.toId];
      if (a == null || b == null) continue;
      final p1 = Offset(a.x * size.width, a.y * size.height);
      final p2 = Offset(b.x * size.width, b.y * size.height);
      final mid = Offset(
        (p1.dx + p2.dx) / 2,
        (p1.dy + p2.dy) / 2 - 22,
      );
      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, p2.dx, p2.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GraphEdgePainter oldDelegate) =>
      oldDelegate.graph != graph;
}
