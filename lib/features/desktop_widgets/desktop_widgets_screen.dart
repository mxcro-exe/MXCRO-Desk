// lib/features/desktop_widgets/desktop_widgets_screen.dart
// Stage 4 Pinned Desktop Glass Widgets (Windows HWND layer + cross-platform manager).
// Supports Drag (🔓) vs Position-Lock (🔒), Desktop Layer vs Always-On-Top,
// and Zero-Load unloading when FeatureModuleId.desktopWidgets is turned OFF.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/desktop/desktop_bridge.dart';
import '../../core/modules/feature_module.dart';
import '../../core/motion/mxcro_skeleton.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../data/db/database_provider.dart';
import '../../data/db/mxcro_database.dart';
import '../notes/notes_notifier.dart';
import '../tasks/tasks_notifier.dart';

const _uuid = Uuid();

Future<String> pinItemToDesktop(
  WidgetRef ref, {
  required String linkedId,
  required String widgetType,
  required String title,
  required String body,
  bool hasCheckbox = false,
  bool checked = false,
}) async {
  final reg = ref.read(moduleRegistryProvider.notifier);
  if (!ref.read(moduleRegistryProvider).isEnabled(FeatureModuleId.desktopWidgets)) {
    await reg.toggleModule(FeatureModuleId.desktopWidgets, true);
  }
  final db = ref.read(databaseProvider);
  final bridge = ref.read(desktopBridgeProvider);
  final existing = await db.select(db.widgetPositions).get();
  final offset = (existing.length % 5) * 32;
  final id = _uuid.v4();
  final x = 80 + offset;
  final y = 90 + offset;
  const w = 310;
  const h = 190;

  await db.widgetPositionsDao.upsert(WidgetPositionsCompanion.insert(
    id: id,
    linkedId: linkedId,
    widgetType: Value(widgetType),
    posX: Value(x),
    posY: Value(y),
    width: const Value(w),
    height: const Value(h),
    layerMode: const Value('always_on_top'),
  ));

  await bridge.spawnWidget(
    id: id,
    title: title,
    body: body,
    x: x,
    y: y,
    width: w,
    height: h,
    locked: false,
    layerMode: 'always_on_top',
    hasCheckbox: hasCheckbox,
    checked: checked,
  );
  return id;
}

final widgetPositionsProvider = StreamProvider<List<WidgetPosition>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.widgetPositionsDao.watchAll();
});

class DesktopWidgetsAdapter implements ModuleLifecycleAdapter {
  DesktopWidgetsAdapter(this._ref) : _bridge = _ref.read(desktopBridgeProvider);

  final Ref _ref;
  final DesktopBridge _bridge;
  bool _loaded = false;
  StreamSubscription<DesktopCallbackEvent>? _eventSub;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> onLoad() async {
    if (_loaded) return;
    _loaded = true;
    _eventSub = _bridge.events.listen(_handleEvent);
    if (_ref.mounted && _ref.read(hasDatabaseProvider)) {
      await _syncExistingWidgets();
    }
  }

  Future<void> _syncExistingWidgets() async {
    final db = _ref.read(databaseProvider);
    final bridge = _ref.read(desktopBridgeProvider);
    final widgets = await (db.select(db.widgetPositions)
          ..where((t) => t.isVisible.equals(true)))
        .get();
    for (final w in widgets) {
      String title = 'Pinned Item';
      String body = '';
      bool hasCheckbox = false;
      bool checked = false;

      if (w.widgetType == 'task') {
        final task = await (db.select(db.tasks)
              ..where((t) => t.id.equals(w.linkedId)))
            .getSingleOrNull();
        if (task != null) {
          title = task.title;
          body = task.dueDate ?? '';
          hasCheckbox = true;
          checked = task.isCompleted;
        }
      } else {
        final note = await db.notesDao.getById(w.linkedId);
        if (note != null) {
          title = note.title.isEmpty ? 'Untitled' : note.title;
          body = note.rawText;
        }
      }

      await bridge.spawnWidget(
        id: w.id,
        title: title,
        body: body,
        x: w.posX,
        y: w.posY,
        width: w.width,
        height: w.height,
        locked: w.isLocked,
        layerMode: w.layerMode,
        hasCheckbox: hasCheckbox,
        checked: checked,
      );
    }
  }

  Future<void> _handleEvent(DesktopCallbackEvent ev) async {
    if (!_ref.read(hasDatabaseProvider)) return;
    final db = _ref.read(databaseProvider);
    final id = ev.args['id'] as String?;
    if (id == null) return;

    if (ev.method == 'widgetMoved') {
      final x = (ev.args['x'] as num?)?.toInt() ?? 100;
      final y = (ev.args['y'] as num?)?.toInt() ?? 100;
      await db.widgetPositionsDao.updatePosition(id, x, y, 0);
    } else if (ev.method == 'widgetLockToggled') {
      final locked = (ev.args['locked'] as bool?) ?? false;
      await db.widgetPositionsDao.setLocked(id, locked);
    } else if (ev.method == 'widgetToggled') {
      final checked = (ev.args['checked'] as bool?) ?? true;
      final wp = await (db.select(db.widgetPositions)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (wp != null && wp.widgetType == 'task') {
        await db.tasksDao.toggleComplete(wp.linkedId, checked);
      }
    }
  }

  @override
  Future<void> onUnload() async {
    if (!_loaded) return;
    _loaded = false;
    final sub = _eventSub;
    _eventSub = null;
    await sub?.cancel();
    await _bridge.destroyAllWidgets();
  }
}

final desktopWidgetsAdapterProvider = Provider<DesktopWidgetsAdapter>((ref) {
  final adapter = DesktopWidgetsAdapter(ref);
  ref.onDispose(adapter.onUnload);
  return adapter;
});

class DesktopWidgetsScreen extends ConsumerStatefulWidget {
  const DesktopWidgetsScreen({super.key});

  @override
  ConsumerState<DesktopWidgetsScreen> createState() =>
      _DesktopWidgetsScreenState();
}

class _DesktopWidgetsScreenState extends ConsumerState<DesktopWidgetsScreen> {
  final _quickTitleCtrl = TextEditingController(text: 'XAU/USD Watchlist');
  final _quickBodyCtrl =
      TextEditingController(text: 'Check NY Open Sweep · 12:00 PM Alert');

  @override
  void dispose() {
    _quickTitleCtrl.dispose();
    _quickBodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pinNewWidget({
    required String linkedId,
    required String widgetType,
    required String title,
    required String body,
    bool hasCheckbox = false,
    bool checked = false,
  }) async {
    await pinItemToDesktop(
      ref,
      linkedId: linkedId,
      widgetType: widgetType,
      title: title,
      body: body,
      hasCheckbox: hasCheckbox,
      checked: checked,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pinned "$title" to Windows screen!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final hasDb = ref.watch(hasDatabaseProvider);
    if (!hasDb) {
      return const Scaffold(body: Center(child: Text('Database offline')));
    }

    final widgetsAsync = ref.watch(widgetPositionsProvider);
    final notes = ref.watch(notesProvider).value ?? const <Note>[];
    final tasks = ref.watch(tasksProvider).value ?? const <Task>[];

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
          'Pinned Desktop Glass Widgets',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MxcroDoubleBezelCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Platform.isWindows
                            ? 'Spawn Live Translucent Desktop Widget'
                            : 'Widget Preview & Position Registry (Spawns native HWNDs on Windows)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Creates a floating Apple-glass widget right on screen. Drag anywhere, tap DRAG/LOCK on its top-right corner, or switch Desktop Layer vs Always Top.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _quickTitleCtrl,
                        style: TextStyle(color: tokens.textPrimary, fontSize: 13.5),
                        decoration: const InputDecoration(
                          labelText: 'Widget Title',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _quickBodyCtrl,
                        maxLines: 2,
                        style: TextStyle(color: tokens.textPrimary, fontSize: 13),
                        decoration: const InputDecoration(
                          labelText: 'Widget Content / Reminder',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          MxcroPillButton(
                            label: 'Pin Quick Widget',
                            compact: true,
                            leadingIcon: LucideIcons300.layoutGrid,
                            onPressed: () async {
                              final title = _quickTitleCtrl.text.trim().isEmpty
                                  ? 'MXCRO Sticky Widget'
                                  : _quickTitleCtrl.text.trim();
                              final body = _quickBodyCtrl.text.trim();
                              final noteId = _uuid.v4();
                              await ref.read(databaseProvider).notesDao.upsert(
                                    NotesCompanion.insert(
                                      id: noteId,
                                      title: Value(title),
                                      rawText: Value(body),
                                      isPinned: const Value(true),
                                    ),
                                  );
                              await _pinNewWidget(
                                linkedId: noteId,
                                widgetType: 'note',
                                title: title,
                                body: body,
                              );
                            },
                          ),
                          if (notes.isNotEmpty)
                            MxcroPillButton(
                              label: 'Pin Latest Note',
                              compact: true,
                              primary: false,
                              leadingIcon: LucideIcons300.pin,
                              onPressed: () {
                                final n = notes.first;
                                _pinNewWidget(
                                  linkedId: n.id,
                                  widgetType: 'note',
                                  title: n.title.isEmpty ? 'Untitled' : n.title,
                                  body: n.rawText,
                                );
                              },
                            ),
                          if (tasks.isNotEmpty)
                            MxcroPillButton(
                              label: 'Pin Top Task',
                              compact: true,
                              primary: false,
                              leadingIcon: LucideIcons300.squareCheck,
                              onPressed: () {
                                final t = tasks.first;
                                _pinNewWidget(
                                  linkedId: t.id,
                                  widgetType: 'task',
                                  title: t.title,
                                  body: t.dueDate ?? 'Active Task',
                                  hasCheckbox: true,
                                  checked: t.isCompleted,
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                Text('Active Pinned Widgets',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),

                widgetsAsync.when(
                  loading: () => const MxcroSkeletonCard(height: 100),
                  error: (e, _) => MxcroInlineErrorBanner(message: '$e'),
                  data: (list) {
                    if (list.isEmpty) {
                      return const MxcroEmptyState(
                        icon: LucideIcons300.layoutGrid,
                        title: 'No pinned desktop widgets',
                        message:
                            'Click "Pin Quick Widget" above to pop a translucent glass widget onto your Windows screen.',
                      );
                    }
                    return Column(
                      children: [
                        for (final wp in list) ...[
                          _PinnedWidgetControlCard(
                            wp: wp,
                            notes: notes,
                            tasks: tasks,
                          ),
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
}

class _PinnedWidgetControlCard extends ConsumerWidget {
  const _PinnedWidgetControlCard({
    required this.wp,
    required this.notes,
    required this.tasks,
  });

  final WidgetPosition wp;
  final List<Note> notes;
  final List<Task> tasks;

  (String, String, bool, bool) _resolveContent() {
    if (wp.widgetType == 'task') {
      final t = tasks.where((e) => e.id == wp.linkedId).firstOrNull;
      if (t != null) {
        return (t.title, t.dueDate ?? 'Active Task', true, t.isCompleted);
      }
    } else {
      final n = notes.where((e) => e.id == wp.linkedId).firstOrNull;
      if (n != null) {
        return (n.title.isEmpty ? 'Untitled' : n.title, n.rawText, false, false);
      }
    }
    return ('Pinned ${wp.widgetType}', '(${wp.posX}, ${wp.posY})', false, false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final db = ref.read(databaseProvider);
    final bridge = ref.read(desktopBridgeProvider);
    final isTop = wp.layerMode == 'always_on_top';
    final (title, body, hasCb, checked) = _resolveContent();

    return MxcroDoubleBezelCard(
      iridescentBorder: wp.isLocked,
      outerRadius: MxcroMetrics.compactOuterRadius,
      bezelInset: 3,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            wp.isLocked ? LucideIcons300.lock : LucideIcons300.unlock,
            size: 18,
            color: wp.isLocked ? tokens.accent : tokens.textSecondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  '${wp.isLocked ? 'Locked' : 'Draggable'} · ${isTop ? 'Always-On-Top' : 'Desktop Layer'} · (${wp.posX}, ${wp.posY})',
                  style: MxcroTypography.mono(
                    color: tokens.textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              MxcroPillButton(
                label: wp.isLocked ? 'Unlock' : 'Lock',
                compact: true,
                primary: false,
                onPressed: () async {
                  await db.widgetPositionsDao.setLocked(wp.id, !wp.isLocked);
                  await bridge.spawnWidget(
                    id: wp.id,
                    title: title,
                    body: body,
                    x: wp.posX,
                    y: wp.posY,
                    width: wp.width,
                    height: wp.height,
                    locked: !wp.isLocked,
                    layerMode: wp.layerMode,
                    hasCheckbox: hasCb,
                    checked: checked,
                  );
                },
              ),
              MxcroPillButton(
                label: isTop ? 'Desktop Layer' : 'Always Top',
                compact: true,
                primary: false,
                onPressed: () async {
                  final next = isTop ? 'desktop' : 'always_on_top';
                  await db.widgetPositionsDao.setLayerMode(wp.id, next);
                  await bridge.spawnWidget(
                    id: wp.id,
                    title: title,
                    body: body,
                    x: wp.posX,
                    y: wp.posY,
                    width: wp.width,
                    height: wp.height,
                    locked: wp.isLocked,
                    layerMode: next,
                    hasCheckbox: hasCb,
                    checked: checked,
                  );
                },
              ),
              IconButton(
                icon: const Icon(LucideIcons300.trash2,
                    size: 16, color: MxcroColors.danger),
                onPressed: () async {
                  await bridge.destroyWidget(wp.id);
                  await db.widgetPositionsDao.deleteWidget(wp.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
