// lib/features/notes/note_editor_screen.dart
// Full-screen Apple-glass Note Editor with slash commands, [[Wiki-Links]],
// Backlinks, Time Machine Version History slider, Self-Destruct timer & word stats.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/motion/mxcro_motion.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../data/db/mxcro_database.dart';
import '../../data/repositories/notes_repository.dart';
import 'knowledge_utils.dart';
import 'notes_notifier.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  bool _showSlashMenu = false;
  bool _showTagEditor = false;
  bool _splitMode = false;
  String? _hydratedNoteId;
  String? _hydratedSplitId;
  late final TextEditingController _splitTitleCtrl;
  late final TextEditingController _splitBodyCtrl;

  static const _slashCommands = [
    ('Heading 1', LucideIcons300.heading1, '# '),
    ('Heading 2', LucideIcons300.heading2, '## '),
    ('Checklist', LucideIcons300.listChecks, '- [ ] '),
    ('Bullet List', LucideIcons300.list, '- '),
    ('Numbered List', LucideIcons300.listOrdered, '1. '),
    ('Callout', LucideIcons300.info, '> Note: '),
    ('Code Block', LucideIcons300.codeXml, '```\n\n```'),
    ('Divider', LucideIcons300.minus, '\n---\n'),
    ('Wiki Link', LucideIcons300.link2, '[[]]'),
    ('Flashcard Q/A', LucideIcons300.circleHelp, 'Q: \nA: '),
  ];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _bodyCtrl = TextEditingController();
    _splitTitleCtrl = TextEditingController();
    _splitBodyCtrl = TextEditingController();
  }

  void _syncOnceIfNeeded(NoteEditorState s) {
    if (_hydratedNoteId == s.noteId) return;
    _hydratedNoteId = s.noteId;
    _titleCtrl.text = s.title;
    _bodyCtrl.text = s.rawText;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(openNoteTabsProvider.notifier).ensureOpen(s.noteId);
      }
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _splitTitleCtrl.dispose();
    _splitBodyCtrl.dispose();
    super.dispose();
  }

  void _onBodyChanged(String text) {
    ref.read(noteEditorProvider.notifier).updateContent(text);
    final cursor = _bodyCtrl.selection.baseOffset;
    if (cursor > 0 && cursor <= text.length && text[cursor - 1] == '/') {
      setState(() => _showSlashMenu = true);
      return;
    }
    if (_showSlashMenu) setState(() => _showSlashMenu = false);
  }

  void _insertSlashBlock(String prefix) {
    final text = _bodyCtrl.text;
    final cursor = _bodyCtrl.selection.baseOffset;
    if (cursor <= 0 || cursor > text.length) {
      setState(() => _showSlashMenu = false);
      return;
    }
    final before = text.substring(0, cursor - 1);
    final after = text.substring(cursor);
    final newText = '$before$prefix$after';
    _bodyCtrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: before.length + prefix.length),
    );
    ref.read(noteEditorProvider.notifier).updateContent(newText);
    setState(() => _showSlashMenu = false);
  }

  Future<void> _followWikiLink(String targetTitle) async {
    await ref.read(noteEditorProvider.notifier).save();
    final repo = ref.read(notesRepoProvider);
    var target = await repo.findByTitle(targetTitle);
    target ??= await repo.getById(await repo.create(title: targetTitle));
    if (target == null) return;
    _hydratedNoteId = null;
    ref.read(activeNoteIdProvider.notifier).select(target.id);
    await ref.read(noteEditorProvider.notifier).openNote(target.id);
  }

  Future<void> _openTimeMachine(Note note) async {
    final snapshots = KnowledgeUtils.parseHistory(note.versionHistoryJson);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.tokens.surfaceElevated,
      isScrollControlled: true,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _TimeMachineSheet(
        snapshots: snapshots,
        onRestore: (snap) async {
          _titleCtrl.text = snap.title;
          _bodyCtrl.text = snap.rawText;
          ref.read(noteEditorProvider.notifier).updateTitle(snap.title);
          ref.read(noteEditorProvider.notifier).updateContent(snap.rawText);
          await ref.read(noteEditorProvider.notifier).save();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final strings = ref.watch(appStringsProvider);
    final editorAsync = ref.watch(noteEditorProvider);
    final activeNote = ref.watch(activeNoteProvider).value;
    final allNotes = ref.watch(notesProvider).value ?? const <Note>[];

    return editorAsync.when(
      loading: () => Scaffold(
        backgroundColor: tokens.canvas,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: tokens.canvas,
        body: Center(child: Text('Error: $e')),
      ),
      data: (state) {
        if (state == null) {
          return Scaffold(
            backgroundColor: tokens.canvas,
            body: Center(child: Text(strings.notes)),
          );
        }
        _syncOnceIfNeeded(state);

        final wikiLinks = KnowledgeUtils.extractWikiLinks(state.rawText);
        final backlinks = activeNote != null
            ? KnowledgeUtils.findBacklinks(activeNote, allNotes)
            : const <Note>[];
        final stats = KnowledgeUtils.computeStats(state.rawText);

        final openTabs = ref.watch(openNoteTabsProvider);
        final splitNoteId = ref.watch(splitNoteIdProvider);
        final splitNote = splitNoteId == null
            ? null
            : allNotes.where((n) => n.id == splitNoteId).firstOrNull;
        if (splitNote != null && _hydratedSplitId != splitNote.id) {
          _hydratedSplitId = splitNote.id;
          _splitTitleCtrl.text = splitNote.title;
          _splitBodyCtrl.text = splitNote.rawText;
        } else if (splitNote == null) {
          _hydratedSplitId = null;
        }

        return Scaffold(
          backgroundColor: tokens.canvas,
          body: SafeArea(
            child: Column(
              children: [
                _EditorTopBar(
                  isSaving: state.isSaving,
                  isDirty: state.isDirty,
                  tags: state.tags,
                  strings: strings,
                  selfDestructAt: activeNote?.selfDestructAt,
                  splitMode: _splitMode,
                  onToggleSplit: () {
                    setState(() => _splitMode = !_splitMode);
                    if (_splitMode && splitNoteId == null) {
                      final fallback = allNotes
                          .where((n) => n.id != state.noteId)
                          .firstOrNull;
                      if (fallback != null) {
                        ref
                            .read(splitNoteIdProvider.notifier)
                            .setNote(fallback.id);
                      }
                    }
                  },
                  onBack: () async {
                    await ref.read(noteEditorProvider.notifier).save();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  onTagsToggle: () =>
                      setState(() => _showTagEditor = !_showTagEditor),
                  onTimeMachine: activeNote != null
                      ? () => _openTimeMachine(activeNote)
                      : null,
                  onMoreOptions: () => _showMoreOptions(context, state.noteId),
                ),

                if (openTabs.isNotEmpty)
                  _WorkspaceNoteTabStrip(
                    tabIds: openTabs,
                    activeId: state.noteId,
                    allNotes: allNotes,
                    onSelect: (id) async {
                      if (id == state.noteId) return;
                      await ref.read(noteEditorProvider.notifier).save();
                      _hydratedNoteId = null;
                      ref.read(activeNoteIdProvider.notifier).select(id);
                      await ref.read(noteEditorProvider.notifier).openNote(id);
                    },
                    onClose: (id) async {
                      final nextId = ref
                          .read(openNoteTabsProvider.notifier)
                          .closeTab(id, currentActiveId: state.noteId);
                      if (nextId != null && nextId != state.noteId) {
                        await ref.read(noteEditorProvider.notifier).save();
                        _hydratedNoteId = null;
                        ref.read(activeNoteIdProvider.notifier).select(nextId);
                        await ref
                            .read(noteEditorProvider.notifier)
                            .openNote(nextId);
                      }
                    },
                    onNewTab: () async {
                      await ref.read(noteEditorProvider.notifier).save();
                      _hydratedNoteId = null;
                      final id =
                          await ref.read(noteEditorProvider.notifier).newNote();
                      ref.read(activeNoteIdProvider.notifier).select(id);
                    },
                  ),

                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: MxcroSprings.appleEase,
                  child: _showTagEditor
                      ? _TagEditor(
                          tags: state.tags,
                          onChanged: (tags) => ref
                              .read(noteEditorProvider.notifier)
                              .updateTags(tags),
                        )
                      : const SizedBox.shrink(),
                ),

                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                              child: TextField(
                                controller: _titleCtrl,
                                onChanged: (t) => ref
                                    .read(noteEditorProvider.notifier)
                                    .updateTitle(t),
                                style: Theme.of(context).textTheme.displaySmall,
                                decoration: InputDecoration(
                                  hintText: strings.noteTitleHint,
                                  hintStyle: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(color: tokens.textMuted),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                maxLines: null,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Divider(
                              height: 1,
                              indent: 24,
                              endIndent: 24,
                              color: tokens.innerBorder,
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                    child: TextField(
                                      controller: _bodyCtrl,
                                      onChanged: _onBodyChanged,
                                      style:
                                          Theme.of(context).textTheme.bodyLarge,
                                      decoration: InputDecoration(
                                        hintText:
                                            'Start writing… type / for blocks or [[Wiki-Link]]',
                                        hintStyle: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(color: tokens.textMuted),
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      maxLines: null,
                                      expands: true,
                                      keyboardType: TextInputType.multiline,
                                    ),
                                  ),
                                  if (_showSlashMenu)
                                    Positioned(
                                      left: 24,
                                      right: 24,
                                      bottom: 12,
                                      child: _SlashCommandPalette(
                                        commands: _slashCommands,
                                        onSelect: _insertSlashBlock,
                                        onDismiss: () => setState(
                                          () => _showSlashMenu = false,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_splitMode) ...[
                        VerticalDivider(width: 1, color: tokens.innerBorder),
                        Expanded(
                          child: Container(
                            color: tokens.surfaceElevated.withValues(alpha: 0.3),
                            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      LucideIcons300.columns2,
                                      size: 14,
                                      color: tokens.accent,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Split Reference Note',
                                      style: MxcroTypography.mono(
                                        color: tokens.accent,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const Spacer(),
                                    DropdownButton<String>(
                                      value: splitNote?.id,
                                      hint: Text(
                                        'Choose note',
                                        style: TextStyle(
                                          color: tokens.textMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                      dropdownColor: tokens.surfaceElevated,
                                      underline: const SizedBox.shrink(),
                                      items: [
                                        for (final n in allNotes)
                                          DropdownMenuItem(
                                            value: n.id,
                                            child: Text(
                                              n.title.isEmpty
                                                  ? 'Untitled'
                                                  : n.title,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: tokens.textPrimary,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                      ],
                                      onChanged: (id) {
                                        _hydratedSplitId = null;
                                        ref
                                            .read(splitNoteIdProvider.notifier)
                                            .setNote(id);
                                      },
                                    ),
                                  ],
                                ),
                                if (splitNote != null) ...[
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _splitTitleCtrl,
                                    onChanged: (v) => ref
                                        .read(notesRepoProvider)
                                        .update(splitNote.id, title: v),
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                    decoration: const InputDecoration(
                                      hintText: 'Reference title…',
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                  ),
                                  Divider(
                                    height: 12,
                                    color: tokens.innerBorder,
                                  ),
                                  Expanded(
                                    child: TextField(
                                      controller: _splitBodyCtrl,
                                      onChanged: (v) => ref
                                          .read(notesRepoProvider)
                                          .update(splitNote.id, rawText: v),
                                      maxLines: null,
                                      expands: true,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                      decoration: const InputDecoration(
                                        hintText: 'Side-by-side notes…',
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                ] else
                                  Expanded(
                                    child: Center(
                                      child: Text(
                                        'Select another note above to compare or co-edit side by side.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: tokens.textMuted,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                if (wikiLinks.isNotEmpty || backlinks.isNotEmpty)
                  _LinksStrip(
                    wikiLinks: wikiLinks,
                    backlinks: backlinks,
                    backlinksTitle: strings.backlinksTitle,
                    onFollowWiki: _followWikiLink,
                    onOpenBacklink: (note) async {
                      await ref.read(noteEditorProvider.notifier).save();
                      _hydratedNoteId = null;
                      ref.read(activeNoteIdProvider.notifier).select(note.id);
                      await ref
                          .read(noteEditorProvider.notifier)
                          .openNote(note.id);
                    },
                  ),

                _EditorBottomBar(
                  stats: stats,
                  onFormatting: _applyFormatting,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _applyFormatting(String prefix, String suffix) {
    final sel = _bodyCtrl.selection;
    if (!sel.isValid) return;
    final text = _bodyCtrl.text;
    final selected = sel.textInside(text);
    final newText =
        text.replaceRange(sel.start, sel.end, '$prefix$selected$suffix');
    final newCursor =
        sel.start + prefix.length + selected.length + suffix.length;
    _bodyCtrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
    ref.read(noteEditorProvider.notifier).updateContent(newText);
  }

  void _showMoreOptions(BuildContext context, String noteId) {
    final tokens = context.tokens;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: tokens.surfaceElevated,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _NoteOptionsSheet(noteId: noteId),
    );
  }
}

class _EditorTopBar extends StatelessWidget {
  const _EditorTopBar({
    required this.isSaving,
    required this.isDirty,
    required this.tags,
    required this.strings,
    required this.selfDestructAt,
    required this.splitMode,
    required this.onToggleSplit,
    required this.onBack,
    required this.onTagsToggle,
    required this.onTimeMachine,
    required this.onMoreOptions,
  });

  final bool isSaving;
  final bool isDirty;
  final List<String> tags;
  final AppStrings strings;
  final int? selfDestructAt;
  final bool splitMode;
  final VoidCallback onToggleSplit;
  final VoidCallback onBack;
  final VoidCallback onTagsToggle;
  final VoidCallback? onTimeMachine;
  final VoidCallback onMoreOptions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          IconButton(
            icon: Icon(LucideIcons300.chevronLeft,
                color: tokens.accent, size: 22),
            onPressed: onBack,
          ),
          Expanded(
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isSaving
                        ? strings.savingStatus
                        : (isDirty ? strings.unsavedStatus : strings.savedStatus),
                    style: MxcroTypography.mono(
                      color: tokens.textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                  if (selfDestructAt != null) ...[
                    const SizedBox(width: 8),
                    const Icon(LucideIcons300.flame,
                        size: 13, color: MxcroColors.warning),
                  ],
                ],
              ),
            ),
          ),
          if (onTimeMachine != null)
            IconButton(
              tooltip: strings.timeMachineTitle,
              icon: Icon(
                LucideIcons300.history,
                color: tokens.textSecondary,
                size: 19,
              ),
              onPressed: onTimeMachine,
            ),
          IconButton(
            tooltip: 'Split Dual Note',
            icon: Icon(
              LucideIcons300.columns2,
              color: splitMode ? tokens.accent : tokens.textSecondary,
              size: 19,
            ),
            onPressed: onToggleSplit,
          ),
          IconButton(
            icon: Icon(
              LucideIcons300.tag,
              color: tags.isNotEmpty ? tokens.accent : tokens.textSecondary,
              size: 19,
            ),
            onPressed: onTagsToggle,
          ),
          IconButton(
            icon: Icon(
              LucideIcons300.ellipsis,
              color: tokens.textSecondary,
              size: 19,
            ),
            onPressed: onMoreOptions,
          ),
        ],
      ),
    );
  }
}

class _LinksStrip extends StatelessWidget {
  const _LinksStrip({
    required this.wikiLinks,
    required this.backlinks,
    required this.backlinksTitle,
    required this.onFollowWiki,
    required this.onOpenBacklink,
  });

  final List<String> wikiLinks;
  final List<Note> backlinks;
  final String backlinksTitle;
  final ValueChanged<String> onFollowWiki;
  final ValueChanged<Note> onOpenBacklink;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: tokens.bezelOuter,
        border: Border(top: BorderSide(color: tokens.innerBorder)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final link in wikiLinks) ...[
              GestureDetector(
                onTap: () => onFollowWiki(link),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: ShapeDecoration(
                    color: tokens.accentMuted,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    '[[$link]]',
                    style: MxcroTypography.mono(
                      color: tokens.accent,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            if (backlinks.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(
                '$backlinksTitle:',
                style: MxcroTypography.mono(
                  color: tokens.textMuted,
                  fontSize: 10.5,
                ),
              ),
              const SizedBox(width: 6),
              for (final b in backlinks) ...[
                GestureDetector(
                  onTap: () => onOpenBacklink(b),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: ShapeDecoration(
                      color: tokens.surfaceElevated,
                      shape: StadiumBorder(
                        side: BorderSide(color: tokens.outerBorder),
                      ),
                    ),
                    child: Text(
                      b.title.isEmpty ? 'Untitled' : b.title,
                      style: TextStyle(
                        color: tokens.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _TimeMachineSheet extends StatefulWidget {
  const _TimeMachineSheet({
    required this.snapshots,
    required this.onRestore,
  });

  final List<NoteVersionSnapshot> snapshots;
  final Future<void> Function(NoteVersionSnapshot) onRestore;

  @override
  State<_TimeMachineSheet> createState() => _TimeMachineSheetState();
}

class _TimeMachineSheetState extends State<_TimeMachineSheet> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex =
        widget.snapshots.isEmpty ? 0 : widget.snapshots.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (widget.snapshots.isEmpty) {
      return const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No previous version snapshots saved yet.'),
        ),
      );
    }

    final snap = widget.snapshots[_selectedIndex];
    final maxIdx = widget.snapshots.length - 1;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(LucideIcons300.history, size: 18, color: tokens.accent),
                const SizedBox(width: 8),
                Text('Time Machine',
                    style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                Text(
                  '${_selectedIndex + 1} / ${widget.snapshots.length}',
                  style: MxcroTypography.mono(
                    color: tokens.textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              snap.timestamp.toLocal().toString().substring(0, 19),
              style: MxcroTypography.mono(color: tokens.accent, fontSize: 11.5),
            ),
            if (maxIdx > 0)
              Slider(
                value: _selectedIndex.toDouble(),
                min: 0,
                max: maxIdx.toDouble(),
                divisions: maxIdx,
                onChanged: (v) => setState(() => _selectedIndex = v.round()),
              ),
            const SizedBox(height: 8),
            MxcroDoubleBezelCard(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                height: 140,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        snap.title.isEmpty ? 'Untitled' : snap.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(snap.rawText,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: MxcroPillButton(
                label: 'Restore This Version',
                leadingIcon: LucideIcons300.rotateCcw,
                onPressed: () async {
                  await widget.onRestore(snap);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagEditor extends StatefulWidget {
  const _TagEditor({required this.tags, required this.onChanged});

  final List<String> tags;
  final ValueChanged<List<String>> onChanged;

  @override
  State<_TagEditor> createState() => _TagEditorState();
}

class _TagEditorState extends State<_TagEditor> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _addTag(String raw) {
    final tag = raw.trim().toLowerCase().replaceAll('#', '');
    if (tag.isEmpty || widget.tags.contains(tag)) return;
    widget.onChanged([...widget.tags, tag]);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final t in widget.tags)
            GestureDetector(
              onTap: () => widget.onChanged(
                widget.tags.where((e) => e != t).toList(),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: ShapeDecoration(
                  color: tokens.accentMuted,
                  shape: const StadiumBorder(),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '#$t',
                      style: MxcroTypography.mono(
                        color: tokens.accent,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(LucideIcons300.x, size: 11, color: tokens.accent),
                  ],
                ),
              ),
            ),
          SizedBox(
            width: 110,
            child: TextField(
              controller: _ctrl,
              style: TextStyle(color: tokens.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'add tag',
                hintStyle: TextStyle(color: tokens.textMuted, fontSize: 13),
                border: InputBorder.none,
                isDense: true,
                prefixText: '#',
                prefixStyle: TextStyle(color: tokens.accent, fontSize: 13),
              ),
              onSubmitted: _addTag,
            ),
          ),
        ],
      ),
    );
  }
}

class _SlashCommandPalette extends StatelessWidget {
  const _SlashCommandPalette({
    required this.commands,
    required this.onSelect,
    required this.onDismiss,
  });

  final List<(String, IconData, String)> commands;
  final ValueChanged<String> onSelect;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return MxcroGlassSurface(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 10, 4),
            child: Row(
              children: [
                Text(
                  'INSERT BLOCK',
                  style: MxcroTypography.mono(
                    color: tokens.textMuted,
                    fontSize: 10.5,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onDismiss,
                  child: Icon(LucideIcons300.x,
                      size: 14, color: tokens.textMuted),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 200,
            child: ListView.builder(
              itemCount: commands.length,
              itemBuilder: (context, i) {
                final (label, icon, prefix) = commands[i];
                return ListTile(
                  dense: true,
                  leading: Icon(icon, size: 16, color: tokens.accent),
                  title: Text(
                    label,
                    style: TextStyle(
                      color: tokens.textPrimary,
                      fontSize: 13.5,
                    ),
                  ),
                  onTap: () => onSelect(prefix),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorBottomBar extends StatelessWidget {
  const _EditorBottomBar({
    required this.stats,
    required this.onFormatting,
  });

  final NoteStats stats;
  final void Function(String prefix, String suffix) onFormatting;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tokens.bezelOuter,
        border: Border(top: BorderSide(color: tokens.innerBorder)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(LucideIcons300.bold, size: 18, color: tokens.textSecondary),
            onPressed: () => onFormatting('**', '**'),
          ),
          IconButton(
            icon: Icon(LucideIcons300.italic, size: 18, color: tokens.textSecondary),
            onPressed: () => onFormatting('_', '_'),
          ),
          IconButton(
            icon: Icon(LucideIcons300.code, size: 18, color: tokens.textSecondary),
            onPressed: () => onFormatting('`', '`'),
          ),
          IconButton(
            icon: Icon(LucideIcons300.link2, size: 18, color: tokens.textSecondary),
            onPressed: () => onFormatting('[[', ']]'),
          ),
          const Spacer(),
          Text(
            '${stats.words}w · ${stats.readingMinutes}m',
            style: MxcroTypography.mono(color: tokens.textMuted, fontSize: 11),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: Icon(LucideIcons300.chevronDown,
                size: 18, color: tokens.textSecondary),
            onPressed: () => FocusScope.of(context).unfocus(),
          ),
        ],
      ),
    );
  }
}

class _NoteOptionsSheet extends ConsumerWidget {
  const _NoteOptionsSheet({required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final strings = ref.watch(appStringsProvider);
    final noteAsync = ref.watch(activeNoteProvider);

    return noteAsync.when(
      loading: () => const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => SizedBox(height: 100, child: Center(child: Text('$e'))),
      data: (note) {
        if (note == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: tokens.outerBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: Icon(
                  note.isPinned ? LucideIcons300.pinOff : LucideIcons300.pin,
                  color: tokens.accent,
                  size: 20,
                ),
                title: Text(
                  note.isPinned ? strings.unpinNote : strings.pinNote,
                  style: TextStyle(color: tokens.textPrimary),
                ),
                onTap: () async {
                  await ref
                      .read(notesRepoProvider)
                      .update(noteId, isPinned: !note.isPinned);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(
                  LucideIcons300.flame,
                  color: MxcroColors.warning,
                  size: 20,
                ),
                title: Text(
                  note.selfDestructAt == null
                      ? '${strings.selfDestructTitle}: 24h'
                      : '${strings.selfDestructTitle}: Turn Off',
                  style: TextStyle(color: tokens.textPrimary),
                ),
                onTap: () async {
                  if (note.selfDestructAt == null) {
                    final exp = DateTime.now()
                        .add(const Duration(hours: 24))
                        .millisecondsSinceEpoch;
                    await ref
                        .read(notesRepoProvider)
                        .update(noteId, selfDestructAt: exp);
                  } else {
                    await ref
                        .read(notesRepoProvider)
                        .update(noteId, clearSelfDestruct: true);
                  }
                  ref.invalidate(activeNoteProvider);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(
                  LucideIcons300.archive,
                  color: tokens.textSecondary,
                  size: 20,
                ),
                title: Text(
                  strings.archiveNote,
                  style: TextStyle(color: tokens.textPrimary),
                ),
                onTap: () async {
                  await ref
                      .read(notesRepoProvider)
                      .update(noteId, isArchived: !note.isArchived);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(
                  LucideIcons300.trash2,
                  color: MxcroColors.danger,
                  size: 20,
                ),
                title: Text(
                  strings.trashNote,
                  style: const TextStyle(color: MxcroColors.danger),
                ),
                onTap: () async {
                  await ref.read(notesRepoProvider).trash(noteId);
                  if (context.mounted) {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WorkspaceNoteTabStrip extends StatelessWidget {
  const _WorkspaceNoteTabStrip({
    required this.tabIds,
    required this.activeId,
    required this.allNotes,
    required this.onSelect,
    required this.onClose,
    required this.onNewTab,
  });

  final List<String> tabIds;
  final String activeId;
  final List<Note> allNotes;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onClose;
  final VoidCallback onNewTab;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final id in tabIds) ...[
            Builder(
              builder: (_) {
                final selected = id == activeId;
                final note = allNotes.where((n) => n.id == id).firstOrNull;
                final title = (note == null || note.title.isEmpty)
                    ? 'Untitled'
                    : note.title;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelect(id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: ShapeDecoration(
                        color: selected
                            ? tokens.accentMuted
                            : tokens.bezelOuter,
                        shape: RoundedSuperellipseBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color:
                                selected ? tokens.accent : tokens.innerBorder,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 140),
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: selected
                                    ? tokens.accent
                                    : tokens.textSecondary,
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (tabIds.length > 1) ...[
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => onClose(id),
                              child: Icon(
                                LucideIcons300.x,
                                size: 12,
                                color: tokens.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
          IconButton(
            tooltip: 'New Note Tab',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 32, height: 32),
            icon: Icon(LucideIcons300.plus, size: 15, color: tokens.accent),
            onPressed: onNewTab,
          ),
        ],
      ),
    );
  }
}
