// lib/data/db/mxcro_database.dart
// MXCRO Desk — Drift database with WAL mode on a background Isolate.
// RAM budget: ~4–6 MB for the connection pool + schema; FTS5 index ~0.5 MB.
//
// Zero-plugin architecture (no Developer Mode symlinks required):
//   - Windows: loads windows/third_party/sqlite3.dll (SQLite 3.54.1 FTS5) via sqlite3/open.dart
//   - Android: bundles eu.simonbinder:sqlite3-native-library:3.52.0 via Gradle + MethodChannel
//   - Storage path resolved via LOCALAPPDATA (Windows) or MethodChannel (Android)

import 'dart:ffi';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/open.dart';

import 'tables.dart';

part 'mxcro_database.g.dart';

const _kStorageChannel = MethodChannel('com.mxcro.desk/storage');

// ─── DAOs ────────────────────────────────────────────────────────────────────

@DriftAccessor(tables: [Notes])
class NotesDao extends DatabaseAccessor<MxcroDatabase> with _$NotesDaoMixin {
  NotesDao(super.db);

  Stream<List<Note>> watchAll() => (select(notes)
        ..where((t) => t.isTrashed.equals(false) & t.isArchived.equals(false))
        ..orderBy([
          (t) => OrderingTerm.desc(t.isPinned),
          (t) => OrderingTerm.desc(t.updatedAt),
        ]))
      .watch();

  Stream<List<Note>> watchPinned() => (select(notes)
        ..where((t) =>
            t.isPinned.equals(true) &
            t.isTrashed.equals(false) &
            t.isArchived.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();

  Future<Note?> getById(String id) =>
      (select(notes)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsert(NotesCompanion companion) =>
      into(notes).insertOnConflictUpdate(companion);

  Future<void> softDelete(String id) => (update(notes)
        ..where((t) => t.id.equals(id)))
      .write(NotesCompanion(
        isTrashed: const Value(true),
        trashedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ));

  Future<void> hardDelete(String id) =>
      (delete(notes)..where((t) => t.id.equals(id))).go();

  Future<int> purgeOldTrash() {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    return (delete(notes)
          ..where((t) =>
              t.isTrashed.equals(true) &
              t.trashedAt.isSmallerThan(Variable(cutoff))))
        .go();
  }

  /// Hard-deletes any self-destructing notes whose expiry timestamp has passed.
  Future<int> purgeExpiredSelfDestruct() {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    return (delete(notes)
          ..where((t) =>
              t.selfDestructAt.isNotNull() &
              t.selfDestructAt.isSmallerOrEqualValue(nowMs)))
        .go();
  }

  Future<Note?> findByTitle(String title) {
    final normalized = title.trim();
    return (select(notes)
          ..where(
              (t) => t.title.equals(normalized) & t.isTrashed.equals(false))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Sanitizes user input into safe FTS5 prefix queries (`"tok1"* "tok2"*`).
  Future<List<String>> ftsSearch(String query) async {
    final tokens = query
        .trim()
        .split(RegExp(r'\s+'))
        .map((t) => t.replaceAll('"', '').trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return [];
    final matchExpr = tokens.map((t) => '"$t"*').join(' ');
    final rows = await db.customSelect(
      'SELECT id FROM notes_fts WHERE notes_fts MATCH ? ORDER BY rank',
      variables: [Variable.withString(matchExpr)],
      readsFrom: {},
    ).get();
    return rows.map((r) => r.read<String>('id')).toList();
  }

  Future<List<Note>> searchNotes(String query) async {
    if (query.trim().isEmpty) return [];
    final ids = await ftsSearch(query);
    if (ids.isEmpty) return [];
    final placeholders = ids.map((_) => '?').join(',');
    final rows = await customSelect(
      'SELECT * FROM notes WHERE id IN ($placeholders) AND is_trashed = 0',
      variables: ids.map(Variable.withString).toList(),
      readsFrom: {notes},
    ).get();
    final byId = {for (final r in rows) notes.map(r.data).id: notes.map(r.data)};
    return [for (final id in ids) if (byId.containsKey(id)) byId[id]!];
  }
}

@DriftAccessor(tables: [Tasks])
class TasksDao extends DatabaseAccessor<MxcroDatabase> with _$TasksDaoMixin {
  TasksDao(super.db);

  Stream<List<Task>> watchAll({bool includeCompleted = false}) {
    return (select(tasks)
          ..where((t) => includeCompleted
              ? const Constant(true)
              : t.isCompleted.equals(false))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.dueDate),
          ]))
        .watch();
  }

  Stream<List<Task>> watchSubtasks(String parentId) =>
      (select(tasks)..where((t) => t.parentId.equals(parentId))).watch();

  Future<void> upsert(TasksCompanion companion) =>
      into(tasks).insertOnConflictUpdate(companion);

  Future<void> complete(String id) => (update(tasks)
        ..where((t) => t.id.equals(id)))
      .write(TasksCompanion(
        isCompleted: const Value(true),
        completedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ));

  Future<void> toggleComplete(String id, bool completed) =>
      (update(tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          isCompleted: Value(completed),
          completedAt: Value(completed ? DateTime.now() : null),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> deleteTask(String id) =>
      (delete(tasks)..where((t) => t.id.equals(id))).go();

  Future<void> reorder(List<String> orderedIds) async {
    await transaction(() async {
      for (int i = 0; i < orderedIds.length; i++) {
        await (update(tasks)..where((t) => t.id.equals(orderedIds[i]))).write(
          TasksCompanion(sortOrder: Value(i)),
        );
      }
    });
  }
}

@DriftAccessor(tables: [Alarms])
class AlarmsDao extends DatabaseAccessor<MxcroDatabase> with _$AlarmsDaoMixin {
  AlarmsDao(super.db);

  Stream<List<Alarm>> watchAll() => (select(alarms)
        ..orderBy([
          (t) => OrderingTerm.asc(t.state),
          (t) => OrderingTerm.asc(t.fireAtMs),
        ]))
      .watch();

  Stream<List<Alarm>> watchPending() => (select(alarms)
        ..where((t) => t.state.equals(1))
        ..orderBy([(t) => OrderingTerm.asc(t.fireAtMs)]))
      .watch();

  Future<Alarm?> getById(String id) =>
      (select(alarms)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsert(AlarmsCompanion companion) =>
      into(alarms).insertOnConflictUpdate(companion);

  Future<void> deleteAlarm(String id) =>
      (delete(alarms)..where((t) => t.id.equals(id))).go();

  Future<void> setState(String id, int state) =>
      (update(alarms)..where((t) => t.id.equals(id))).write(
        AlarmsCompanion(
          state: Value(state),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<List<Alarm>> getDueAlarms(DateTime now) => (select(alarms)
        ..where((t) =>
            t.state.equals(1) &
            t.fireAtMs.isSmallerOrEqualValue(now.millisecondsSinceEpoch)))
      .get();
}

@DriftAccessor(tables: [WidgetPositions])
class WidgetPositionsDao extends DatabaseAccessor<MxcroDatabase>
    with _$WidgetPositionsDaoMixin {
  WidgetPositionsDao(super.db);

  Stream<List<WidgetPosition>> watchAll() =>
      (select(widgetPositions)..where((t) => t.isVisible.equals(true))).watch();

  Future<void> upsert(WidgetPositionsCompanion companion) =>
      into(widgetPositions).insertOnConflictUpdate(companion);

  Future<void> updatePosition(String id, int x, int y, int monitor) =>
      (update(widgetPositions)..where((t) => t.id.equals(id))).write(
        WidgetPositionsCompanion(
          posX: Value(x),
          posY: Value(y),
          monitorIndex: Value(monitor),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> setLocked(String id, bool locked) =>
      (update(widgetPositions)..where((t) => t.id.equals(id))).write(
        WidgetPositionsCompanion(
          isLocked: Value(locked),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> setLayerMode(String id, String layerMode) =>
      (update(widgetPositions)..where((t) => t.id.equals(id))).write(
        WidgetPositionsCompanion(
          layerMode: Value(layerMode),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> deleteWidget(String id) =>
      (delete(widgetPositions)..where((t) => t.id.equals(id))).go();
}

@DriftAccessor(tables: [ClipboardEntries])
class ClipboardDao extends DatabaseAccessor<MxcroDatabase>
    with _$ClipboardDaoMixin {
  ClipboardDao(super.db);

  Stream<List<ClipboardEntry>> watchRecent({int limit = 60}) =>
      (select(clipboardEntries)
            ..orderBy([
              (t) => OrderingTerm.desc(t.isPinned),
              (t) => OrderingTerm.desc(t.createdAt),
            ])
            ..limit(limit))
          .watch();

  Future<void> addEntry(ClipboardEntriesCompanion entry) =>
      into(clipboardEntries).insertOnConflictUpdate(entry);

  Future<void> togglePin(String id, bool pinned) =>
      (update(clipboardEntries)..where((t) => t.id.equals(id))).write(
        ClipboardEntriesCompanion(isPinned: Value(pinned)),
      );

  Future<void> deleteEntry(String id) =>
      (delete(clipboardEntries)..where((t) => t.id.equals(id))).go();

  Future<void> clearUnpinned() => (delete(clipboardEntries)
        ..where((t) => t.isPinned.equals(false)))
      .go();
}

@DriftAccessor(tables: [PromptTemplates, TextSnippets, VaultSecrets])
class VibeCoderDao extends DatabaseAccessor<MxcroDatabase>
    with _$VibeCoderDaoMixin {
  VibeCoderDao(super.db);

  Stream<List<PromptTemplate>> watchPrompts() => (select(promptTemplates)
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();

  Future<void> upsertPrompt(PromptTemplatesCompanion entry) =>
      into(promptTemplates).insertOnConflictUpdate(entry);

  Future<void> deletePrompt(String id) =>
      (delete(promptTemplates)..where((t) => t.id.equals(id))).go();

  Stream<List<TextSnippet>> watchSnippets() => (select(textSnippets)
        ..orderBy([(t) => OrderingTerm.asc(t.trigger)]))
      .watch();

  Future<void> upsertSnippet(TextSnippetsCompanion entry) =>
      into(textSnippets).insertOnConflictUpdate(entry);

  Future<void> deleteSnippet(String id) =>
      (delete(textSnippets)..where((t) => t.id.equals(id))).go();

  Stream<List<VaultSecret>> watchSecrets() => (select(vaultSecrets)
        ..orderBy([
          (t) => OrderingTerm.asc(t.envName),
          (t) => OrderingTerm.asc(t.keyName),
        ]))
      .watch();

  Future<void> upsertSecret(VaultSecretsCompanion entry) =>
      into(vaultSecrets).insertOnConflictUpdate(entry);

  Future<void> deleteSecret(String id) =>
      (delete(vaultSecrets)..where((t) => t.id.equals(id))).go();
}

@DriftAccessor(tables: [SyncOutbox])
class SyncOutboxDao extends DatabaseAccessor<MxcroDatabase>
    with _$SyncOutboxDaoMixin {
  SyncOutboxDao(super.db);

  Stream<List<SyncOutboxData>> watchPending() => (select(syncOutbox)
        ..where((t) => t.synced.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.createdAtMs)]))
      .watch();

  Future<List<SyncOutboxData>> getPending() => (select(syncOutbox)
        ..where((t) => t.synced.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.createdAtMs)]))
      .get();

  Future<void> enqueue(SyncOutboxCompanion entry) =>
      into(syncOutbox).insertOnConflictUpdate(entry);

  Future<void> markSynced(List<String> ids) async {
    if (ids.isEmpty) return;
    await (update(syncOutbox)..where((t) => t.id.isIn(ids))).write(
      const SyncOutboxCompanion(synced: Value(true)),
    );
  }
}

// ─── Database ────────────────────────────────────────────────────────────────

@DriftDatabase(
  tables: [
    Notes,
    Tasks,
    Alarms,
    ClipboardEntries,
    WidgetPositions,
    PromptTemplates,
    TextSnippets,
    VaultSecrets,
    SyncOutbox,
  ],
  daos: [
    NotesDao,
    TasksDao,
    AlarmsDao,
    WidgetPositionsDao,
    ClipboardDao,
    VibeCoderDao,
    SyncOutboxDao,
  ],
)
class MxcroDatabase extends _$MxcroDatabase {
  MxcroDatabase(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createFts5();
          await _createTriggers();
          await _setPragmas();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(widgetPositions);
          }
          if (from < 3) {
            await m.createTable(promptTemplates);
            await m.createTable(textSnippets);
            await m.createTable(vaultSecrets);
            await m.createTable(syncOutbox);
          }
        },
        beforeOpen: (details) async {
          await _setPragmas();
        },
      );

  Future<void> _setPragmas() async {
    await customStatement('PRAGMA journal_mode=WAL');
    await customStatement('PRAGMA synchronous=NORMAL');
    await customStatement('PRAGMA foreign_keys=ON');
    await customStatement('PRAGMA cache_size=-8000'); // 8 MB page cache
    await customStatement('PRAGMA temp_store=MEMORY');
  }

  Future<void> _createFts5() async {
    await customStatement(
      'CREATE VIRTUAL TABLE IF NOT EXISTS notes_fts USING fts5('
      'id UNINDEXED, title, raw_text, tags_json, '
      "content='notes', content_rowid='rowid', "
      "tokenize='unicode61 remove_diacritics 2'"
      ')',
    );
  }

  Future<void> _createTriggers() async {
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS notes_fts_insert
      AFTER INSERT ON notes BEGIN
        INSERT INTO notes_fts(rowid, id, title, raw_text, tags_json)
        VALUES (new.rowid, new.id, new.title, new.raw_text, new.tags_json);
      END
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS notes_fts_update
      AFTER UPDATE ON notes BEGIN
        INSERT INTO notes_fts(notes_fts, rowid, id, title, raw_text, tags_json)
        VALUES ('delete', old.rowid, old.id, old.title, old.raw_text, old.tags_json);
        INSERT INTO notes_fts(rowid, id, title, raw_text, tags_json)
        VALUES (new.rowid, new.id, new.title, new.raw_text, new.tags_json);
      END
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS notes_fts_delete
      AFTER DELETE ON notes BEGIN
        INSERT INTO notes_fts(notes_fts, rowid, id, title, raw_text, tags_json)
        VALUES ('delete', old.rowid, old.id, old.title, old.raw_text, old.tags_json);
      END
    ''');
  }
}

// ─── Isolate bootstrap (called from main()) ───────────────────────────────────

/// Opens the database on a dedicated background isolate (WAL mode + FTS5).
/// RAM: ~0.3 MB for the DriftIsolate port + 1 background isolate.
Future<MxcroDatabase> openDatabase() async {
  if (Platform.isAndroid) {
    try {
      DynamicLibrary.open('libsqlite3.so');
    } on ArgumentError {
      await _kStorageChannel.invokeMethod<void>('ensureSqliteLoaded');
    }
  }

  final windowsDll = _resolveWindowsSqliteDll();
  if (windowsDll != null) {
    _configureWindowsSqlite(windowsDll);
  }

  final dbFile = await _dbFile();
  await dbFile.parent.create(recursive: true);

  final isolate = await DriftIsolate.spawn(
    () => _openConnection(dbFile, windowsDll),
  );
  final conn = await isolate.connect();
  return MxcroDatabase(conn);
}

String? _resolveWindowsSqliteDll() {
  if (!Platform.isWindows) return null;
  final exeDir = p.dirname(Platform.resolvedExecutable);
  final nextToExe = p.join(exeDir, 'sqlite3.dll');
  if (File(nextToExe).existsSync()) return nextToExe;

  final devThirdParty =
      p.join(Directory.current.path, 'windows', 'third_party', 'sqlite3.dll');
  if (File(devThirdParty).existsSync()) return devThirdParty;
  return null;
}

void _configureWindowsSqlite(String dllPath) {
  open.overrideFor(
    OperatingSystem.windows,
    () => DynamicLibrary.open(dllPath),
  );
}

Future<File> _dbFile() async {
  if (Platform.isWindows) {
    final base = Platform.environment['LOCALAPPDATA'] ??
        Directory.systemTemp.path;
    return File(p.join(base, 'MxcroDesk', 'mxcro_desk_v2.db'));
  }
  if (Platform.isAndroid) {
    final filesDir =
        await _kStorageChannel.invokeMethod<String>('getFilesDir');
    final base = filesDir ?? Directory.systemTemp.path;
    return File(p.join(base, 'mxcro_desk_v2.db'));
  }
  return File(p.join(Directory.systemTemp.path, 'mxcro_desk_v2.db'));
}

QueryExecutor _openConnection(File file, String? windowsDll) {
  if (windowsDll != null) {
    _configureWindowsSqlite(windowsDll);
  }
  return NativeDatabase(file, logStatements: false);
}
