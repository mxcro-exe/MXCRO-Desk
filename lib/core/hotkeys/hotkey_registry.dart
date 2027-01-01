// lib/core/hotkeys/hotkey_registry.dart
// Stage 4 Global Hotkey Registry, Conflict Detector & Spotlight Command Palette.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/database_provider.dart';
import '../../data/repositories/notes_repository.dart';
import '../../features/notes/note_editor_screen.dart';
import '../../features/notes/notes_notifier.dart';
import '../../features/tasks/tasks_notifier.dart';
import '../desktop/desktop_bridge.dart';
import '../modules/feature_module.dart';
import '../utils/local_prefs.dart';
import '../theme/mxcro_surfaces.dart';
import '../theme/mxcro_theme.dart';
import '../theme/mxcro_tokens.dart';

// Win32 Modifiers
abstract final class Win32Modifiers {
  static const int alt = 0x0001;
  static const int ctrl = 0x0002;
  static const int shift = 0x0004;
  static const int win = 0x0008;
}

enum HotkeyActionId {
  quickNote(101, 'Quick Note', 'Ctrl + Alt + N', 0x0003, 0x4E),
  quickReminder(102, 'Quick Reminder', 'Ctrl + Alt + R', 0x0003, 0x52),
  stickyScratchpad(103, 'Mini Scratchpad', 'Ctrl + Alt + T', 0x0003, 0x54),
  commandPalette(104, 'Global Search Palette', 'Alt + Space', 0x0001, 0x20),
  screenSnip(105, 'Instant Screen Snip', 'Ctrl + Shift + S', 0x0006, 0x53),
  clipboardHistory(106, 'Clipboard History', 'Ctrl + Alt + V', 0x0003, 0x56),
  eyedropper(107, 'Eyedropper Sampler', 'Ctrl + Alt + C', 0x0003, 0x43),
  pinWindowTop(108, 'Pin Window On-Top', 'Ctrl + Alt + P', 0x0003, 0x50),
  aiPromptVault(109, 'AI Prompt Vault', 'Ctrl + Alt + I', 0x0003, 0x49);

  const HotkeyActionId(
    this.nativeId,
    this.title,
    this.defaultShortcut,
    this.defaultModifiers,
    this.defaultVk,
  );

  final int nativeId;
  final String title;
  final String defaultShortcut;
  final int defaultModifiers;
  final int defaultVk;
}

class HotkeyBinding {
  const HotkeyBinding({
    required this.action,
    required this.modifiers,
    required this.vk,
    required this.label,
    this.registered = true,
    this.hasConflict = false,
  });

  final HotkeyActionId action;
  final int modifiers;
  final int vk;
  final String label;
  final bool registered;
  final bool hasConflict;

  String get comboKey => '$modifiers:$vk';

  HotkeyBinding copyWith({
    int? modifiers,
    int? vk,
    String? label,
    bool? registered,
    bool? hasConflict,
  }) =>
      HotkeyBinding(
        action: action,
        modifiers: modifiers ?? this.modifiers,
        vk: vk ?? this.vk,
        label: label ?? this.label,
        registered: registered ?? this.registered,
        hasConflict: hasConflict ?? this.hasConflict,
      );
}

class HotkeyRegistryNotifier extends Notifier<Map<HotkeyActionId, HotkeyBinding>> {
  static const _prefKey = 'custom_hotkeys';

  @override
  Map<HotkeyActionId, HotkeyBinding> build() {
    final saved = LocalPrefs.instance.readMap(_prefKey);
    return {
      for (final a in HotkeyActionId.values)
        a: _fromSavedOrDefault(a, saved?[a.name]),
    };
  }

  HotkeyBinding _fromSavedOrDefault(HotkeyActionId a, Object? raw) {
    if (raw is Map) {
      final mods = raw['mods'];
      final vk = raw['vk'];
      final label = raw['label'];
      if (mods is int && vk is int && label is String && label.isNotEmpty) {
        return HotkeyBinding(action: a, modifiers: mods, vk: vk, label: label);
      }
    }
    return HotkeyBinding(
      action: a,
      modifiers: a.defaultModifiers,
      vk: a.defaultVk,
      label: a.defaultShortcut,
    );
  }

  void _persist() {
    LocalPrefs.instance.write(
      _prefKey,
      {
        for (final e in state.entries)
          e.key.name: {
            'mods': e.value.modifiers,
            'vk': e.value.vk,
            'label': e.value.label,
          },
      },
    );
  }

  Future<void> resetDefaults(ModuleRegistryState modules) async {
    state = {
      for (final a in HotkeyActionId.values)
        a: HotkeyBinding(
          action: a,
          modifiers: a.defaultModifiers,
          vk: a.defaultVk,
          label: a.defaultShortcut,
        ),
    };
    await LocalPrefs.instance.write(_prefKey, null);
    await syncWithModules(modules);
  }

  /// Checks whether `(modifiers, vk)` collides with another action.
  HotkeyActionId? findConflict(
    HotkeyActionId target,
    int modifiers,
    int vk,
  ) {
    final key = '$modifiers:$vk';
    for (final entry in state.entries) {
      if (entry.key != target && entry.value.comboKey == key) {
        return entry.key;
      }
    }
    return null;
  }

  Future<bool> rebind(
    HotkeyActionId action, {
    required int modifiers,
    required int vk,
    required String label,
  }) async {
    final conflict = findConflict(action, modifiers, vk);
    if (conflict != null) {
      state = {
        ...state,
        action: state[action]!.copyWith(hasConflict: true),
      };
      return false;
    }

    final bridge = ref.read(desktopBridgeProvider);
    final ok = await bridge.registerHotkey(action.nativeId, modifiers, vk);
    state = {
      ...state,
      action: HotkeyBinding(
        action: action,
        modifiers: modifiers,
        vk: vk,
        label: label,
        registered: ok,
        hasConflict: !ok,
      ),
    };
    _persist();
    return ok;
  }

  Future<void> syncWithModules(ModuleRegistryState modules) async {
    final bridge = ref.read(desktopBridgeProvider);
    final captureOn = modules.isEnabled(FeatureModuleId.screenCapture);
    final clipOn = modules.isEnabled(FeatureModuleId.clipboardHistory);
    final vibeOn = modules.isEnabled(FeatureModuleId.vibeCoderTools);

    for (final b in state.values) {
      final shouldBind = switch (b.action) {
        HotkeyActionId.screenSnip => captureOn,
        HotkeyActionId.clipboardHistory || HotkeyActionId.eyedropper => clipOn,
        HotkeyActionId.aiPromptVault => vibeOn,
        _ => true,
      };
      if (shouldBind) {
        await bridge.registerHotkey(b.action.nativeId, b.modifiers, b.vk);
      } else {
        await bridge.unregisterHotkey(b.action.nativeId);
      }
    }
  }
}

final hotkeyRegistryProvider = NotifierProvider<HotkeyRegistryNotifier,
    Map<HotkeyActionId, HotkeyBinding>>(
  HotkeyRegistryNotifier.new,
);

/// Spotlight Capture / Global FTS5 Search Palette (Alt+Space / Quick Note / Quick Reminder).
enum SpotlightMode { search, quickNote, quickReminder }

class SpotlightPaletteDialog extends ConsumerStatefulWidget {
  const SpotlightPaletteDialog({super.key, this.initialMode = SpotlightMode.search});

  final SpotlightMode initialMode;

  @override
  ConsumerState<SpotlightPaletteDialog> createState() =>
      _SpotlightPaletteDialogState();
}

class _SpotlightPaletteDialogState extends ConsumerState<SpotlightPaletteDialog> {
  late SpotlightMode _mode;
  final _ctrl = TextEditingController();
  String _status = '';

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final hasDb = ref.read(hasDatabaseProvider);
    if (!hasDb) return;

    if (_mode == SpotlightMode.quickNote) {
      final id = await ref
          .read(notesRepoProvider)
          .create(title: text.split('\n').first, rawText: text);
      if (!mounted) return;
      ref.read(activeNoteIdProvider.notifier).select(id);
      await ref.read(noteEditorProvider.notifier).openNote(id);
      if (mounted) {
        Navigator.of(context).pop();
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NoteEditorScreen()),
        );
      }
      return;
    }

    if (_mode == SpotlightMode.quickReminder) {
      final res = await ref.read(tasksNotifierProvider.notifier).quickAdd(text);
      if (mounted) {
        setState(() => _status = 'Saved "${res.title}"');
        _ctrl.clear();
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final hasDb = ref.watch(hasDatabaseProvider);
    final query = _ctrl.text.trim();
    final searchAsync = hasDb && _mode == SpotlightMode.search && query.isNotEmpty
        ? ref.watch(notesSearchResultsProvider)
        : null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: MxcroGlassSurface(
          borderRadius: 24,
          blurSigma: 28,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Mode tabs
              Wrap(
                spacing: 8,
                children: [
                  _ModeChip(
                    label: 'FTS5 Search',
                    icon: LucideIcons300.search,
                    selected: _mode == SpotlightMode.search,
                    onTap: () {
                      setState(() => _mode = SpotlightMode.search);
                      if (hasDb) {
                        ref
                            .read(notesSearchQueryProvider.notifier)
                            .setQuery(_ctrl.text.trim());
                      }
                    },
                  ),
                  _ModeChip(
                    label: 'Quick Note',
                    icon: LucideIcons300.notebookPen,
                    selected: _mode == SpotlightMode.quickNote,
                    onTap: () => setState(() => _mode = SpotlightMode.quickNote),
                  ),
                  _ModeChip(
                    label: 'Quick Reminder',
                    icon: LucideIcons300.alarmClockPlus,
                    selected: _mode == SpotlightMode.quickReminder,
                    onTap: () =>
                        setState(() => _mode = SpotlightMode.quickReminder),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(LucideIcons300.sparkles, size: 18, color: tokens.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      autofocus: true,
                      onChanged: (v) {
                        setState(() => _status = '');
                        if (hasDb && _mode == SpotlightMode.search) {
                          ref
                              .read(notesSearchQueryProvider.notifier)
                              .setQuery(v);
                        }
                      },
                      onSubmitted: (_) => _submit(),
                      style: TextStyle(color: tokens.textPrimary, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: switch (_mode) {
                          SpotlightMode.search => 'Search all notes via FTS5…',
                          SpotlightMode.quickNote =>
                            'Capture instant note -> Enter…',
                          SpotlightMode.quickReminder =>
                            '"Check XAU/USD tomorrow 12 pm !high #trading"',
                        },
                        hintStyle: TextStyle(color: tokens.textMuted),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  if (_mode != SpotlightMode.search)
                    MxcroPillButton(
                      label: 'Save',
                      compact: true,
                      onPressed: _submit,
                    ),
                ],
              ),
              if (_status.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  _status,
                  style: MxcroTypography.mono(
                    color: MxcroColors.success,
                    fontSize: 12,
                  ),
                ),
              ],
              if (searchAsync != null)
                searchAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(12),
                    child: LinearProgressIndicator(),
                  ),
                  error: (e, _) => Text('Search error: $e'),
                  data: (notes) {
                    if (notes.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          'No matching notes',
                          style: TextStyle(color: tokens.textMuted),
                        ),
                      );
                    }
                    return ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: notes.length,
                        itemBuilder: (context, i) {
                          final note = notes[i];
                          return ListTile(
                            dense: true,
                            leading: Icon(LucideIcons300.fileText,
                                size: 16, color: tokens.accent),
                            title: Text(
                              note.title.isEmpty ? 'Untitled' : note.title,
                              style: TextStyle(color: tokens.textPrimary),
                            ),
                            subtitle: Text(
                              note.rawText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: tokens.textMuted),
                            ),
                            onTap: () async {
                              ref
                                  .read(activeNoteIdProvider.notifier)
                                  .select(note.id);
                              await ref
                                  .read(noteEditorProvider.notifier)
                                  .openNote(note.id);
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const NoteEditorScreen(),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: ShapeDecoration(
          color: selected ? tokens.accentMuted : tokens.bezelOuter,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? tokens.accent : tokens.outerBorder,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: selected ? tokens.accent : tokens.textSecondary),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? tokens.accent : tokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
