// lib/features/notes/notes_notifier.dart
// Riverpod 3.x Notifiers for Notes list, FTS5 search, and Note Editor autosave.

import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/mxcro_database.dart';
import '../../data/repositories/notes_repository.dart';

final notesProvider = StreamProvider<List<Note>>((ref) {
  final repo = ref.watch(notesRepoProvider);
  return repo.watchAll();
});

final pinnedNotesProvider = StreamProvider<List<Note>>((ref) {
  final repo = ref.watch(notesRepoProvider);
  return repo.watchPinned();
});

class NotesSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final notesSearchQueryProvider =
    NotifierProvider<NotesSearchQueryNotifier, String>(
  NotesSearchQueryNotifier.new,
);

final notesSearchResultsProvider =
    FutureProvider.autoDispose<List<Note>>((ref) async {
  final query = ref.watch(notesSearchQueryProvider);
  if (query.trim().isEmpty) return [];
  final repo = ref.watch(notesRepoProvider);
  return repo.search(query);
});

class ActiveNoteIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final activeNoteIdProvider = NotifierProvider<ActiveNoteIdNotifier, String?>(
  ActiveNoteIdNotifier.new,
);

final activeNoteProvider = FutureProvider.autoDispose<Note?>((ref) async {
  final id = ref.watch(activeNoteIdProvider);
  if (id == null) return null;
  final repo = ref.watch(notesRepoProvider);
  return repo.getById(id);
});

class NoteEditorState {
  const NoteEditorState({
    required this.noteId,
    required this.title,
    required this.rawText,
    required this.tags,
    this.isDirty = false,
    this.isSaving = false,
  });

  final String noteId;
  final String title;
  final String rawText;
  final List<String> tags;
  final bool isDirty;
  final bool isSaving;

  NoteEditorState copyWith({
    String? title,
    String? rawText,
    List<String>? tags,
    bool? isDirty,
    bool? isSaving,
  }) =>
      NoteEditorState(
        noteId: noteId,
        title: title ?? this.title,
        rawText: rawText ?? this.rawText,
        tags: tags ?? this.tags,
        isDirty: isDirty ?? this.isDirty,
        isSaving: isSaving ?? this.isSaving,
      );
}

class NoteEditorNotifier extends AsyncNotifier<NoteEditorState?> {
  Timer? _autosaveTimer;

  @override
  Future<NoteEditorState?> build() async {
    ref.onDispose(() => _autosaveTimer?.cancel());
    return null;
  }

  Future<void> openNote(String noteId) async {
    _autosaveTimer?.cancel();
    state = const AsyncLoading();
    final repo = ref.read(notesRepoProvider);
    final note = await repo.getById(noteId);
    if (note == null) {
      state = const AsyncData(null);
      return;
    }
    final tags = note.tagsJson.isNotEmpty
        ? (jsonDecode(note.tagsJson) as List).cast<String>()
        : <String>[];
    state = AsyncData(NoteEditorState(
      noteId: noteId,
      title: note.title,
      rawText: note.rawText,
      tags: tags,
    ));
  }

  Future<String> newNote() async {
    final repo = ref.read(notesRepoProvider);
    final id = await repo.create(title: '', rawText: '');
    await openNote(id);
    return id;
  }

  void updateTitle(String title) {
    _mutate((s) => s.copyWith(title: title, isDirty: true));
    _scheduleAutosave();
  }

  void updateContent(String rawText) {
    _mutate((s) => s.copyWith(rawText: rawText, isDirty: true));
    _scheduleAutosave();
  }

  void updateTags(List<String> tags) {
    _mutate((s) => s.copyWith(tags: tags, isDirty: true));
    _scheduleAutosave();
  }

  void _mutate(NoteEditorState Function(NoteEditorState) fn) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(fn(current));
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 900), save);
  }

  Future<void> save() async {
    _autosaveTimer?.cancel();
    final s = state.value;
    if (s == null || !s.isDirty) return;
    _mutate((cur) => cur.copyWith(isSaving: true));
    final repo = ref.read(notesRepoProvider);
    await repo.update(
      s.noteId,
      title: s.title,
      rawText: s.rawText,
      tags: s.tags,
    );
    if (!ref.mounted) return;
    _mutate((cur) => cur.copyWith(isDirty: false, isSaving: false));
  }
}

final noteEditorProvider =
    AsyncNotifierProvider<NoteEditorNotifier, NoteEditorState?>(
  NoteEditorNotifier.new,
);

/// Browser-style open workspace note tabs.
class OpenNoteTabsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void ensureOpen(String noteId) {
    if (!state.contains(noteId)) {
      state = [...state, noteId];
    }
  }

  String? closeTab(String noteId, {String? currentActiveId}) {
    final next = state.where((id) => id != noteId).toList();
    state = next;
    if (currentActiveId == noteId) {
      return next.isNotEmpty ? next.last : null;
    }
    return currentActiveId;
  }
}

final openNoteTabsProvider =
    NotifierProvider<OpenNoteTabsNotifier, List<String>>(
  OpenNoteTabsNotifier.new,
);

class SplitNoteIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setNote(String? id) => state = id;
}

final splitNoteIdProvider = NotifierProvider<SplitNoteIdNotifier, String?>(
  SplitNoteIdNotifier.new,
);
