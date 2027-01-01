// lib/data/repositories/notes_repository.dart
// Pure domain layer — wraps NotesDao and handles ID generation, version history.

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../db/database_provider.dart';
import '../db/mxcro_database.dart';

const _uuid = Uuid();

final notesRepoProvider = Provider<NotesRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return NotesRepository(db.notesDao);
});

class NotesRepository {
  NotesRepository(this._dao);

  final NotesDao _dao;

  Stream<List<Note>> watchAll() => _dao.watchAll();
  Stream<List<Note>> watchPinned() => _dao.watchPinned();
  Future<Note?> getById(String id) => _dao.getById(id);
  Future<List<Note>> search(String query) => _dao.searchNotes(query);

  Future<String> create({
    String title = '',
    String blocksJson = '[]',
    String rawText = '',
    List<String> tags = const [],
    String? accentColor,
    String folderPath = '',
  }) async {
    final id = _uuid.v4();
    await _dao.upsert(NotesCompanion.insert(
      id: id,
      title: Value(title),
      blocksJson: Value(blocksJson),
      rawText: Value(rawText),
      tagsJson: Value(jsonEncode(tags)),
      accentColor: Value(accentColor),
      folderPath: Value(folderPath),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    ));
    return id;
  }

  Future<void> update(
    String id, {
    String? title,
    String? blocksJson,
    String? rawText,
    List<String>? tags,
    String? accentColor,
    bool? isPinned,
    bool? isArchived,
    String? folderPath,
    List<String>? wikiLinks,
    int? selfDestructAt,
    bool clearSelfDestruct = false,
  }) async {
    final existing = await _dao.getById(id);
    if (existing == null) return;

    final history = List<Map<String, dynamic>>.from(
      jsonDecode(existing.versionHistoryJson) as List,
    );
    if (existing.title.isNotEmpty || existing.rawText.isNotEmpty) {
      history.add({
        'ts': existing.updatedAt.millisecondsSinceEpoch,
        'title': existing.title,
        'rawText': existing.rawText,
      });
      if (history.length > 50) history.removeAt(0);
    }

    await _dao.upsert(NotesCompanion(
      id: Value(id),
      title: title != null ? Value(title) : const Value.absent(),
      blocksJson:
          blocksJson != null ? Value(blocksJson) : const Value.absent(),
      rawText: rawText != null ? Value(rawText) : const Value.absent(),
      tagsJson:
          tags != null ? Value(jsonEncode(tags)) : const Value.absent(),
      accentColor:
          accentColor != null ? Value(accentColor) : const Value.absent(),
      isPinned: isPinned != null ? Value(isPinned) : const Value.absent(),
      isArchived:
          isArchived != null ? Value(isArchived) : const Value.absent(),
      folderPath:
          folderPath != null ? Value(folderPath) : const Value.absent(),
      wikiLinksJson: wikiLinks != null
          ? Value(jsonEncode(wikiLinks))
          : const Value.absent(),
      selfDestructAt: clearSelfDestruct
          ? const Value(null)
          : (selfDestructAt != null
              ? Value(selfDestructAt)
              : const Value.absent()),
      versionHistoryJson: Value(jsonEncode(history)),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<Note?> findByTitle(String title) => _dao.findByTitle(title);
  Future<void> trash(String id) => _dao.softDelete(id);
  Future<void> hardDelete(String id) => _dao.hardDelete(id);
  Future<int> purgeOldTrash() => _dao.purgeOldTrash();
  Future<int> purgeExpiredSelfDestruct() => _dao.purgeExpiredSelfDestruct();
}
