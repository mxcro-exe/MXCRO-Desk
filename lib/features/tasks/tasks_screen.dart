// lib/features/tasks/tasks_screen.dart
// Tasks & Smart Alarms hub — offline NLP quick-add, Signature Checkbox Celebration,
// priority stripes, and Drift SQLite persistence.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/motion/mxcro_motion.dart';
import '../../core/motion/mxcro_skeleton.dart';
import '../../core/nlp/nlp_parser.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../core/utils/chime_player.dart';
import '../../data/db/mxcro_database.dart';
import '../alarms/alarms_screen.dart';
import '../desktop_widgets/desktop_widgets_screen.dart';
import 'tasks_notifier.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final _quickAddCtrl = TextEditingController();
  bool _isAdding = false;
  NlpResult? _lastParsed;

  @override
  void dispose() {
    _quickAddCtrl.dispose();
    super.dispose();
  }

  void _onQuickAddChanged(String text) {
    if (text.trim().isEmpty) {
      setState(() => _lastParsed = null);
      return;
    }
    setState(() => _lastParsed = MxcroNlpParser.parse(text));
  }

  Future<void> _submitQuickAdd() async {
    final text = _quickAddCtrl.text.trim();
    if (text.isEmpty || _isAdding) return;
    setState(() => _isAdding = true);
    try {
      await ref.read(tasksNotifierProvider.notifier).quickAdd(text);
      _quickAddCtrl.clear();
      if (mounted) {
        setState(() {
          _isAdding = false;
          _lastParsed = null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final tasksAsync = ref.watch(tasksProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= MxcroMetrics.mobileBreakpoint;
    final hPad = isWide ? 32.0 : 16.0;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Padding(
                padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(strings.tasks, style: textTheme.displaySmall),
                              const SizedBox(height: 2),
                              Text(
                                'Offline NLP Parser · Exact Local Alarms',
                                style: MxcroTypography.mono(
                                  color: tokens.textMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        MxcroPillButton(
                          label: 'Alarms',
                          compact: true,
                          primary: false,
                          leadingIcon: LucideIcons300.alarmClock,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AlarmsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _QuickAddBar(
                      controller: _quickAddCtrl,
                      hint: strings.quickAddHint,
                      isAdding: _isAdding,
                      parsed: _lastParsed,
                      onChanged: _onQuickAddChanged,
                      onSubmit: _submitQuickAdd,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        tasksAsync.when(
          data: (tasks) {
            if (tasks.isEmpty) {
              return SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: MxcroEmptyState(
                        icon: LucideIcons300.squareCheck,
                        title: strings.noTasks,
                        message:
                            'Try typing: "Check XAU/USD tomorrow 12 pm !high #trading"',
                      ),
                    ),
                  ),
                ),
              );
            }
            return SliverReorderableList(
              itemCount: tasks.length,
              onReorderItem: (oldIndex, newIndex) async {
                final reordered = [...tasks];
                final moved = reordered.removeAt(oldIndex);
                reordered.insert(newIndex, moved);
                await ref
                    .read(tasksNotifierProvider.notifier)
                    .reorder([for (final t in reordered) t.id]);
              },
              itemBuilder: (context, i) {
                final task = tasks[i];
                return Center(
                  key: ValueKey('task_${task.id}'),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
                      child: Row(
                        children: [
                          ReorderableDragStartListener(
                            index: i,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Icon(
                                LucideIcons300.gripVertical,
                                size: 16,
                                color: tokens.textMuted,
                              ),
                            ),
                          ),
                          Expanded(child: _TaskItemCard(task: task)),
                          IconButton(
                            tooltip: 'Pin Task as Desktop Widget',
                            icon: Icon(
                              LucideIcons300.pin,
                              size: 16,
                              color: tokens.accent,
                            ),
                            onPressed: () async {
                              await pinItemToDesktop(
                                ref,
                                linkedId: task.id,
                                widgetType: 'task',
                                title: task.title,
                                body: task.dueDate ?? 'Active Task',
                                hasCheckbox: true,
                                checked: task.isCompleted,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Pinned "${task.title}" to Desktop!',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
          loading: () => SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, _) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
                    child: const MxcroSkeletonCard(height: 82, lines: 1),
                  ),
                ),
              ),
              childCount: 3,
            ),
          ),
          error: (e, _) => SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPad),
                  child: MxcroInlineErrorBanner(message: 'Tasks error: $e'),
                ),
              ),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }
}

class _QuickAddBar extends StatelessWidget {
  const _QuickAddBar({
    required this.controller,
    required this.hint,
    required this.isAdding,
    required this.parsed,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final String hint;
  final bool isAdding;
  final NlpResult? parsed;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return MxcroDoubleBezelCard(
      iridescentBorder: true,
      outerRadius: MxcroMetrics.compactOuterRadius,
      bezelInset: 3,
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons300.zap, size: 17, color: tokens.accent),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  onSubmitted: (_) => onSubmit(),
                  style: TextStyle(color: tokens.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(color: tokens.textMuted, fontSize: 13),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  textInputAction: TextInputAction.done,
                ),
              ),
              const SizedBox(width: 8),
              if (isAdding)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: tokens.accent,
                  ),
                )
              else
                MxcroPillButton(
                  label: 'Add',
                  compact: true,
                  leadingIcon: LucideIcons300.plus,
                  onPressed: onSubmit,
                ),
            ],
          ),
          if (parsed != null && controller.text.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _NlpPreview(parsed: parsed!),
            ),
        ],
      ),
    );
  }
}

class _NlpPreview extends StatelessWidget {
  const _NlpPreview({required this.parsed});

  final NlpResult parsed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (parsed.dueDate != null)
          _NlpPill(
            icon: LucideIcons300.calendarClock,
            label: _fmtDate(parsed.dueDate!),
            color: tokens.accent,
          ),
        if (parsed.rrule != null)
          _NlpPill(
            icon: LucideIcons300.repeat,
            label: parsed.rrule!,
            color: MxcroColors.success,
          ),
        if (parsed.priority > 0)
          _NlpPill(
            icon: LucideIcons300.flag,
            label: ['', 'Low', 'Medium', 'High', 'Critical'][parsed.priority],
            color: [
              tokens.textMuted,
              tokens.textMuted,
              MxcroColors.warning,
              MxcroColors.danger,
              MxcroColors.danger,
            ][parsed.priority],
          ),
        for (final t in parsed.tags)
          _NlpPill(
            icon: LucideIcons300.hash,
            label: t,
            color: tokens.textSecondary,
          ),
      ],
    );
  }

  String _fmtDate(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final p = dt.hour >= 12 ? 'pm' : 'am';
    return '${dt.day}/${dt.month} $h:$m$p';
  }
}

class _NlpPill extends StatelessWidget {
  const _NlpPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.14),
        shape: StadiumBorder(
          side: BorderSide(color: color.withValues(alpha: 0.32)),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: MxcroTypography.mono(color: color, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _TaskItemCard extends ConsumerWidget {
  const _TaskItemCard({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = task.tagsJson.isNotEmpty
        ? (jsonDecode(task.tagsJson) as List).cast<String>()
        : <String>[];
    final tagLabel = tags.isNotEmpty
        ? '#${tags.first}'
        : (task.priority >= 3 ? '!high' : null);
    final subtitle = [
      if (task.dueDate != null) task.dueDate!.replaceFirst('T', ' ').substring(0, 16),
      if (task.rrule != null) task.rrule!,
    ].join(' · ');

    return Dismissible(
      key: ValueKey('task_${task.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) =>
          ref.read(tasksNotifierProvider.notifier).delete(task.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: ShapeDecoration(
          color: MxcroColors.danger.withValues(alpha: 0.18),
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(MxcroMetrics.compactOuterRadius),
          ),
        ),
        child: const Icon(LucideIcons300.trash2, color: MxcroColors.danger),
      ),
      child: SignatureCheckboxTile(
        title: task.title,
        subtitle: subtitle.isEmpty ? null : subtitle,
        tag: tagLabel,
        checked: task.isCompleted,
        onPlayChime: () =>
            ref.read(chimePlayerProvider).playCompletionChime(),
        onToggle: (checked) => ref
            .read(tasksNotifierProvider.notifier)
            .toggleComplete(task.id, checked),
      ),
    );
  }
}
