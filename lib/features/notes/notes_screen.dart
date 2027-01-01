// lib/features/notes/notes_screen.dart
// Notes hub — Apple Double-Bezel grid, FTS5 instant offline search, pinned bar.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/modules/feature_module.dart';
import '../../core/motion/mxcro_motion.dart';
import '../../core/motion/mxcro_skeleton.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../data/db/mxcro_database.dart';
import '../desktop_widgets/desktop_widgets_screen.dart';
import 'flashcards_screen.dart';
import 'knowledge_graph_screen.dart';
import 'note_editor_screen.dart';
import 'notes_notifier.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openNote(BuildContext context, String noteId) async {
    ref.read(activeNoteIdProvider.notifier).select(noteId);
    await ref.read(noteEditorProvider.notifier).openNote(noteId);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) => const NoteEditorScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: MxcroSprings.appleEase,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Future<void> _newNote(BuildContext context) async {
    final id = await ref.read(noteEditorProvider.notifier).newNote();
    if (!context.mounted) return;
    ref.read(activeNoteIdProvider.notifier).select(id);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NoteEditorScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final notesAsync = ref.watch(notesProvider);
    final searchAsync = ref.watch(notesSearchResultsProvider);
    final knowledgeOn = ref
        .watch(moduleRegistryProvider)
        .isEnabled(FeatureModuleId.knowledgeGraph);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= MxcroMetrics.mobileBreakpoint;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  isWide ? 32 : 16,
                  16,
                  isWide ? 32 : 16,
                  16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(strings.notes, style: textTheme.displaySmall),
                              const SizedBox(height: 2),
                              Text(
                                'SQLite FTS5 · Offline Knowledge Vault',
                                style: MxcroTypography.mono(
                                  color: tokens.textMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _SearchToggle(
                          isSearching: _isSearching,
                          controller: _searchController,
                          hint: strings.searchNotes,
                          onToggle: () {
                            setState(() => _isSearching = !_isSearching);
                            if (!_isSearching) {
                              _searchController.clear();
                              ref
                                  .read(notesSearchQueryProvider.notifier)
                                  .setQuery('');
                            }
                          },
                          onChanged: (q) => ref
                              .read(notesSearchQueryProvider.notifier)
                              .setQuery(q),
                        ),
                        const SizedBox(width: 10),
                        MxcroPillButton(
                          label: strings.newNote,
                          compact: true,
                          leadingIcon: LucideIcons300.squarePen,
                          onPressed: () => _newNote(context),
                        ),
                      ],
                    ),
                    if (knowledgeOn) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          MxcroPillButton(
                            label: strings.knowledgeGraphTitle,
                            compact: true,
                            primary: false,
                            leadingIcon: LucideIcons300.network,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const KnowledgeGraphScreen(),
                              ),
                            ),
                          ),
                          MxcroPillButton(
                            label: strings.flashcardsTitle,
                            compact: true,
                            primary: false,
                            leadingIcon: LucideIcons300.layers,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const FlashcardsScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        if (!_isSearching)
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: _PinnedRow(onTap: (id) => _openNote(context, id)),
              ),
            ),
          ),

        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16),
                child: _isSearching
                    ? _SearchResultsList(
                        async: searchAsync,
                        onTap: (id) => _openNote(context, id),
                      )
                    : _NotesGrid(
                        async: notesAsync,
                        emptyTitle: strings.noNotes,
                        newNoteLabel: strings.newNote,
                        onNewNote: () => _newNote(context),
                        onTap: (id) => _openNote(context, id),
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

class _SearchToggle extends StatelessWidget {
  const _SearchToggle({
    required this.isSearching,
    required this.controller,
    required this.hint,
    required this.onToggle,
    required this.onChanged,
  });

  final bool isSearching;
  final TextEditingController controller;
  final String hint;
  final VoidCallback onToggle;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: isSearching
          ? SizedBox(
              key: const ValueKey('search_field'),
              width: 220,
              child: MxcroDoubleBezelCard(
                outerRadius: 16,
                bezelInset: 2,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        autofocus: true,
                        onChanged: onChanged,
                        style: TextStyle(
                          color: tokens.textPrimary,
                          fontSize: 13.5,
                        ),
                        decoration: InputDecoration(
                          hintText: hint,
                          hintStyle: TextStyle(
                            color: tokens.textMuted,
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onToggle,
                      child: Icon(
                        LucideIcons300.x,
                        size: 16,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : MxcroDoubleBezelCard(
              key: const ValueKey('search_btn'),
              outerRadius: 14,
              bezelInset: 2,
              padding: const EdgeInsets.all(9),
              onTap: onToggle,
              child: Icon(
                LucideIcons300.search,
                color: tokens.textSecondary,
                size: 18,
              ),
            ),
    );
  }
}

class _PinnedRow extends ConsumerWidget {
  const _PinnedRow({required this.onTap});

  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pinnedAsync = ref.watch(pinnedNotesProvider);
    final tokens = context.tokens;
    final width = MediaQuery.sizeOf(context).width;
    final hPad = width >= MxcroMetrics.mobileBreakpoint ? 32.0 : 16.0;

    return pinnedAsync.when(
      data: (pinned) {
        if (pinned.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: SizedBox(
            height: 124,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: hPad),
              itemCount: pinned.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final note = pinned[i];
                return SizedBox(
                  width: 200,
                  child: MxcroDoubleBezelCard(
                    iridescentBorder: true,
                    outerRadius: MxcroMetrics.compactOuterRadius,
                    bezelInset: 3,
                    padding: const EdgeInsets.all(14),
                    onTap: () => onTap(note.id),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons300.pin,
                                size: 12, color: tokens.accent),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                note.title.isEmpty ? 'Untitled' : note.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: Text(
                            note.rawText,
                            maxLines: 3,
                            overflow: TextOverflow.fade,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _NotesGrid extends StatelessWidget {
  const _NotesGrid({
    required this.async,
    required this.emptyTitle,
    required this.newNoteLabel,
    required this.onNewNote,
    required this.onTap,
  });

  final AsyncValue<List<Note>> async;
  final String emptyTitle;
  final String newNoteLabel;
  final VoidCallback onNewNote;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width > 1060 ? 3 : width > 660 ? 2 : 1;

    return async.when(
      data: (notes) {
        if (notes.isEmpty) {
          return MxcroEmptyState(
            icon: LucideIcons300.notebookPen,
            title: emptyTitle,
            message:
                'Capture structured markdown, [[wiki-links]], or Q:/A: study cards directly into local WAL SQLite.',
            actionLabel: newNoteLabel,
            onAction: onNewNote,
          );
        }
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: columns == 1 ? 2.1 : 1.25,
          ),
          itemCount: notes.length,
          itemBuilder: (context, i) => _NoteCard(
            note: notes[i],
            onTap: () => onTap(notes[i].id),
          ),
        );
      },
      loading: () => const Column(
        children: [
          MxcroSkeletonCard(height: 120),
          SizedBox(height: 12),
          MxcroSkeletonCard(height: 120),
        ],
      ),
      error: (e, _) => MxcroInlineErrorBanner(message: 'Failed to load notes: $e'),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  const _NoteCard({required this.note, required this.onTap});

  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final tags = note.tagsJson.isNotEmpty
        ? (jsonDecode(note.tagsJson) as List).cast<String>()
        : <String>[];

    return MxcroDoubleBezelCard(
      iridescentBorder: note.isPinned,
      outerRadius: MxcroMetrics.compactOuterRadius,
      bezelInset: 3,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  note.title.isEmpty ? 'Untitled' : note.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Pin as Desktop Widget',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                icon: Icon(
                  LucideIcons300.layoutGrid,
                  size: 14,
                  color: tokens.accent,
                ),
                onPressed: () async {
                  final title = note.title.isEmpty ? 'Untitled' : note.title;
                  await pinItemToDesktop(
                    ref,
                    linkedId: note.id,
                    widgetType: 'note',
                    title: title,
                    body: note.rawText,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Pinned "$title" to Desktop!')),
                    );
                  }
                },
              ),
              if (note.isPinned)
                Icon(LucideIcons300.pin, size: 14, color: tokens.accent),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              note.rawText.isEmpty ? 'Empty note…' : note.rawText,
              maxLines: 4,
              overflow: TextOverflow.fade,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: note.rawText.isEmpty
                        ? tokens.textMuted
                        : tokens.textSecondary,
                  ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (tags.isNotEmpty)
                Expanded(
                  child: Wrap(
                    spacing: 5,
                    children: tags
                        .take(3)
                        .map(
                          (t) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: ShapeDecoration(
                              color: tokens.accentMuted,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              '#$t',
                              style: MxcroTypography.mono(
                                color: tokens.accent,
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                )
              else
                const Spacer(),
              Text(
                _formatDate(note.updatedAt),
                style: MxcroTypography.mono(
                  color: tokens.textMuted,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _SearchResultsList extends StatelessWidget {
  const _SearchResultsList({required this.async, required this.onTap});

  final AsyncValue<List<Note>> async;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return async.when(
      data: (notes) {
        if (notes.isEmpty) {
          return const MxcroEmptyState(
            icon: LucideIcons300.search,
            title: 'No matching notes',
            message: 'Try another keyword, tag, or phrase indexed by SQLite FTS5.',
          );
        }
        return Column(
          children: [
            for (final note in notes) ...[
              SizedBox(
                height: 150,
                child: _NoteCard(note: note, onTap: () => onTap(note.id)),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
      loading: () => const MxcroSkeletonCard(height: 120),
      error: (e, _) => MxcroInlineErrorBanner(message: 'FTS5 search error: $e'),
    );
  }
}
