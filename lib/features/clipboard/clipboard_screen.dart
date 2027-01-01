// lib/features/clipboard/clipboard_screen.dart
// Stage 4 Clipboard History Ring + Pixel Eyedropper (0 MB / 0% CPU when OFF).

import 'dart:async';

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

const _uuid = Uuid();

final clipboardEntriesProvider = StreamProvider<List<ClipboardEntry>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.clipboardDao.watchRecent();
});

class ClipboardAdapter implements ModuleLifecycleAdapter {
  ClipboardAdapter(this._ref) : _bridge = _ref.read(desktopBridgeProvider);

  final Ref _ref;
  final DesktopBridge _bridge;
  bool _loaded = false;
  StreamSubscription<DesktopCallbackEvent>? _sub;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> onLoad() async {
    if (_loaded) return;
    _loaded = true;
    await _bridge.setClipboardListening(true);
    _sub = _bridge.events.listen((ev) async {
      if (ev.method == 'clipboardUpdated' &&
          _ref.mounted &&
          _ref.read(hasDatabaseProvider)) {
        final text = (ev.args['text'] as String?)?.trim() ?? '';
        if (text.isEmpty) return;
        await _ref.read(databaseProvider).clipboardDao.addEntry(
              ClipboardEntriesCompanion.insert(
                id: _uuid.v4(),
                type: const Value('text'),
                content: Value(text),
              ),
            );
      }
    });
  }

  @override
  Future<void> onUnload() async {
    if (!_loaded) return;
    _loaded = false;
    final sub = _sub;
    _sub = null;
    await sub?.cancel();
    await _bridge.setClipboardListening(false);
  }
}

final clipboardAdapterProvider = Provider<ClipboardAdapter>((ref) {
  final adapter = ClipboardAdapter(ref);
  ref.onDispose(adapter.onUnload);
  return adapter;
});

class ClipboardScreen extends ConsumerStatefulWidget {
  const ClipboardScreen({super.key});

  @override
  ConsumerState<ClipboardScreen> createState() => _ClipboardScreenState();
}

class _ClipboardScreenState extends ConsumerState<ClipboardScreen> {
  String _sampledHex = '#0A84FF';

  Future<void> _sampleColor() async {
    final hex = await ref.read(desktopBridgeProvider).samplePixelHex();
    await ref.read(desktopBridgeProvider).writeClipboardText(hex);
    if (mounted) {
      setState(() => _sampledHex = hex);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sampled & copied $hex')),
      );
    }
  }

  Future<void> _captureCurrentClipboard() async {
    if (!ref.read(hasDatabaseProvider)) return;
    final text = await ref.read(desktopBridgeProvider).readClipboardText();
    if (text.trim().isEmpty) return;
    await ref.read(databaseProvider).clipboardDao.addEntry(
          ClipboardEntriesCompanion.insert(
            id: _uuid.v4(),
            type: const Value('text'),
            content: Value(text.trim()),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final hasDb = ref.watch(hasDatabaseProvider);
    if (!hasDb) {
      return const Scaffold(body: Center(child: Text('Database offline')));
    }
    final entriesAsync = ref.watch(clipboardEntriesProvider);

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
          'Clipboard Ring & Eyedropper',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await ref.read(databaseProvider).clipboardDao.clearUnpinned();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cleared unpinned entries')),
                );
              }
            },
            icon: Icon(LucideIcons300.trash2, size: 15, color: tokens.textMuted),
            label: Text(
              'Clear Unpinned',
              style: TextStyle(color: tokens.textMuted, fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          children: [
            MxcroDoubleBezelCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Color(int.parse(_sampledHex.replaceFirst('#', '0xFF'))),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: tokens.outerBorder),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _sampledHex,
                    style: MxcroTypography.mono(
                      color: tokens.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  MxcroPillButton(
                    label: 'Eyedropper',
                    compact: true,
                    primary: false,
                    leadingIcon: LucideIcons300.pipette,
                    onPressed: _sampleColor,
                  ),
                  const SizedBox(width: 8),
                  MxcroPillButton(
                    label: 'Snap Clipboard',
                    compact: true,
                    leadingIcon: LucideIcons300.clipboardPaste,
                    onPressed: _captureCurrentClipboard,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: entriesAsync.when(
                loading: () => const MxcroSkeletonCard(height: 100),
                error: (e, _) => MxcroInlineErrorBanner(message: '$e'),
                data: (items) {
                  if (items.isEmpty) {
                    return const Center(
                      child: MxcroEmptyState(
                        icon: LucideIcons300.clipboardList,
                        title: 'Clipboard ring is empty',
                        message:
                            'Copy text anywhere (event-driven WM_CLIPBOARDUPDATE) or tap Snap Clipboard.',
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final entry = items[i];
                      return MxcroDoubleBezelCard(
                        outerRadius: MxcroMetrics.compactOuterRadius,
                        bezelInset: 3,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                entry.content,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                entry.isPinned
                                    ? LucideIcons300.pin
                                    : LucideIcons300.pinOff,
                                size: 16,
                                color: entry.isPinned
                                    ? tokens.accent
                                    : tokens.textMuted,
                              ),
                              onPressed: () => ref
                                  .read(databaseProvider)
                                  .clipboardDao
                                  .togglePin(entry.id, !entry.isPinned),
                            ),
                            IconButton(
                              icon: Icon(LucideIcons300.copy,
                                  size: 16, color: tokens.accent),
                              onPressed: () async {
                                await ref
                                    .read(desktopBridgeProvider)
                                    .writeClipboardText(entry.content);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Copied to clipboard'),
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
