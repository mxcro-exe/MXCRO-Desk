// lib/data/db/tables.dart
// Drift table definitions for MXCRO Desk (Stages 2-6, Schema v3).
// RAM impact: Drift itself ~1.2 MB; WAL mode + background isolate ~0.3 MB overhead.
//
// FTS5 notes_fts virtual table is created via raw SQL in MxcroDatabase._createFts5()
// and kept in sync via triggers in _createTriggers().

import 'package:drift/drift.dart';

class Notes extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get blocksJson => text().withDefault(const Constant('[]'))();
  TextColumn get rawText => text().withDefault(const Constant(''))();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get accentColor => text().nullable()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  BoolColumn get isTrashed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get trashedAt => dateTime().nullable()();
  IntColumn get selfDestructAt => integer().nullable()();
  TextColumn get folderPath => text().withDefault(const Constant(''))();
  TextColumn get wikiLinksJson => text().withDefault(const Constant('[]'))();
  TextColumn get versionHistoryJson =>
      text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Tasks extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get parentId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  // 0=none 1=low 2=medium 3=high 4=critical
  IntColumn get priority => integer().withDefault(const Constant(0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get dueDate => text().nullable()();
  TextColumn get rrule => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get folderPath => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Alarms extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get linkedTaskId => text().nullable()();
  TextColumn get linkedNoteId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get body => text().withDefault(const Constant(''))();
  IntColumn get fireAtMs => integer()();
  TextColumn get rrule => text().nullable()();
  // 'gentle_ping' | 'persistent_alarm' | 'silent'
  TextColumn get alertMode =>
      text().withDefault(const Constant('gentle_ping'))();
  // Asset filename e.g. 'aurora_chime.wav' or absolute custom path
  TextColumn get ringtonePath =>
      text().withDefault(const Constant('aurora_chime.wav'))();
  // 0 = snoozed/dismissed; 1 = pending; 2 = fired; 3 = completed
  IntColumn get state => integer().withDefault(const Constant(1))();
  // Anti-snooze challenge: 'none' | 'math' | 'shake' | 'phrase'
  TextColumn get challenge => text().withDefault(const Constant('none'))();
  IntColumn get platformHandle => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class ClipboardEntries extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get type => text().withDefault(const Constant('text'))();
  TextColumn get content => text().withDefault(const Constant(''))();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class WidgetPositions extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get linkedId => text()();
  TextColumn get widgetType => text().withDefault(const Constant('note'))();
  IntColumn get posX => integer().withDefault(const Constant(100))();
  IntColumn get posY => integer().withDefault(const Constant(100))();
  IntColumn get width => integer().withDefault(const Constant(300))();
  IntColumn get height => integer().withDefault(const Constant(200))();
  IntColumn get monitorIndex => integer().withDefault(const Constant(0))();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();
  TextColumn get layerMode => text().withDefault(const Constant('desktop'))();
  BoolColumn get isVisible => boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ─── Stage 5: Vibe-Coder & Encrypted .env Vault ──────────────────────────────

class PromptTemplates extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get title => text()();
  TextColumn get category => text().withDefault(const Constant('General'))();
  TextColumn get templateBody => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class TextSnippets extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get trigger => text()();
  TextColumn get expansion => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class VaultSecrets extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get envName => text()();
  TextColumn get keyName => text()();
  TextColumn get cipherValue => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ─── Stage 6: Delta Sync Outbox & Tombstones ─────────────────────────────────

class SyncOutbox extends Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  // 'note' | 'task' | 'alarm'
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  // 'upsert' | 'delete'
  TextColumn get op => text()();
  TextColumn get payloadJson => text().withDefault(const Constant('{}'))();
  IntColumn get createdAtMs => integer()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
