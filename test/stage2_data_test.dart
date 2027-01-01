// test/stage2_data_test.dart
// Stage 2 comprehensive verification suite:
//   1. Offline NLP Parser (dates, times, recurrence, priorities, tags, edge cases)
//   2. Drift SQLite WAL + FTS5 full-text search (English + Tamil Unicode61)
//   3. NotesRepository & TasksRepository CRUD, version history, 30-day trash purge
//   4. AlarmsDao state machine & WidgetPositions persistence
//   5. Widget tests for NotesScreen & TasksScreen inside MxcroWorkspaceShell

import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mxcro_desk/app/app.dart';
import 'package:mxcro_desk/core/nlp/nlp_parser.dart';
import 'package:mxcro_desk/data/db/database_provider.dart';
import 'package:mxcro_desk/data/db/mxcro_database.dart';
import 'package:mxcro_desk/data/repositories/notes_repository.dart';
import 'package:mxcro_desk/data/repositories/tasks_repository.dart';
import 'package:mxcro_desk/features/notes/notes_screen.dart';
import 'package:mxcro_desk/features/tasks/tasks_screen.dart';
import 'package:sqlite3/open.dart';

void _ensureTestSqlite() {
  if (Platform.isWindows) {
    final dll = File('windows/third_party/sqlite3.dll').absolute.path;
    if (File(dll).existsSync()) {
      open.overrideFor(
        OperatingSystem.windows,
        () => ffi.DynamicLibrary.open(dll),
      );
    }
  }
}

MxcroDatabase _makeTestDb() => MxcroDatabase(
      NativeDatabase.memory(logStatements: false),
    );

Future<void> _pumpTransition(WidgetTester tester, [int millis = 320]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: millis));
}

void main() {
  setUpAll(_ensureTestSqlite);

  group('Stage 2 - NLP Parser', () {
    test('parses title, dueDate, priority, tags from quick-add string', () {
      final r = MxcroNlpParser.parse(
        'Check XAU/USD trade tomorrow 12 pm !high #trading #gold',
      );
      expect(r.title, contains('Check'));
      expect(r.title, contains('XAU/USD'));
      expect(r.dueDate, isNotNull);
      expect(r.dueDate!.hour, 12);
      expect(r.priority, 3);
      expect(r.tags, containsAll(['trading', 'gold']));
    });

    test('parses recurrence "every month on the 5th at 9am"', () {
      final r = MxcroNlpParser.parse('Pay rent every month on the 5th at 9am');
      expect(r.title, contains('Pay rent'));
      expect(r.rrule, contains('FREQ=MONTHLY'));
      expect(r.rrule, contains('BYMONTHDAY=5'));
      expect(r.dueDate!.hour, 9);
    });

    test('parses "every Monday" recurrence and month-day like "Jan 15"', () {
      final r1 = MxcroNlpParser.parse('Team standup every Monday 9am !medium');
      expect(r1.rrule, contains('FREQ=WEEKLY'));
      expect(r1.rrule, contains('BYDAY=MO'));
      expect(r1.priority, 2);

      final r2 = MxcroNlpParser.parse('Renew domain Jan 15 10am');
      expect(r2.dueDate, isNotNull);
      expect(r2.dueDate!.month, 1);
      expect(r2.dueDate!.day, 15);
      expect(r2.dueDate!.hour, 10);
    });

    test('handles empty input and critical !! shorthand gracefully', () {
      final empty = MxcroNlpParser.parse('');
      expect(empty.title, 'Untitled');
      expect(empty.dueDate, isNull);
      expect(empty.priority, 0);
      expect(empty.tags, isEmpty);

      final critical = MxcroNlpParser.parse('Server is down !!');
      expect(critical.priority, 4);
    });

    test('parses "in 3 hours" relative time', () {
      final before = DateTime.now();
      final r = MxcroNlpParser.parse('Call back in 3 hours');
      final after = DateTime.now();
      expect(r.dueDate, isNotNull);
      expect(
        r.dueDate!.isAfter(before.add(const Duration(hours: 2, minutes: 58))),
        isTrue,
      );
      expect(
        r.dueDate!.isBefore(after.add(const Duration(hours: 3, minutes: 2))),
        isTrue,
      );
    });
  });

  group('Stage 2 - Drift SQLite, FTS5 & Repositories', () {
    late MxcroDatabase db;
    late NotesRepository notesRepo;
    late TasksRepository tasksRepo;

    setUp(() {
      db = _makeTestDb();
      notesRepo = NotesRepository(db.notesDao);
      tasksRepo = TasksRepository(db.tasksDao);
    });

    tearDown(() => db.close());

    test('NotesRepository CRUD, version history, and FTS5 search (EN + Tamil)',
        () async {
      final id1 = await notesRepo.create(
        title: 'XAU/USD Liquidity Setup',
        rawText: 'Watch London high sweep before NY open entry.',
        tags: ['trading', 'gold'],
      );
      await notesRepo.create(
        title: 'தமிழ் குறிப்பு',
        rawText: 'நாளை காலை மின்சார கட்டணம் செலுத்த வேண்டும்.',
        tags: ['home'],
      );

      // Update note -> saves previous snapshot into versionHistoryJson
      await notesRepo.update(
        id1,
        rawText: 'Watch London high sweep + FVG confirmation.',
        isPinned: true,
      );
      final updated = await notesRepo.getById(id1);
      expect(updated, isNotNull);
      expect(updated!.isPinned, isTrue);
      expect(updated.versionHistoryJson, contains('London high sweep'));

      // FTS5 search English
      final enHits = await notesRepo.search('Liquidity');
      expect(enHits.map((n) => n.id), contains(id1));

      // FTS5 search Tamil
      final taHits = await notesRepo.search('மின்சார');
      expect(taHits.length, 1);
      expect(taHits.first.title, 'தமிழ் குறிப்பு');
    });

    test('TasksRepository create, toggleComplete, and reorder', () async {
      final t1 = await tasksRepo.create(title: 'Alpha task', priority: 1);
      final t2 = await tasksRepo.create(title: 'Beta task', priority: 3);

      await tasksRepo.reorder([t2, t1]);
      final list = await tasksRepo.watchAll().first;
      expect(list.first.id, t2);
      expect(list.last.id, t1);

      await tasksRepo.toggleComplete(t2, true);
      final active = await tasksRepo.watchAll(includeCompleted: false).first;
      expect(active.map((t) => t.id), isNot(contains(t2)));
    });

    test('AlarmsDao state machine & WidgetPositions persistence', () async {
      const alarmId = '00000000-0000-4000-8000-000000000001';
      final fireAt = DateTime.now().add(const Duration(hours: 1));
      await db.alarmsDao.upsert(AlarmsCompanion.insert(
        id: alarmId,
        title: 'Standup',
        fireAtMs: fireAt.millisecondsSinceEpoch,
      ));

      var alarm = await db.alarmsDao.getById(alarmId);
      expect(alarm!.state, 1);

      await db.alarmsDao.setState(alarmId, 2);
      alarm = await db.alarmsDao.getById(alarmId);
      expect(alarm!.state, 2);

      await db.alarmsDao.setState(alarmId, 3);
      alarm = await db.alarmsDao.getById(alarmId);
      expect(alarm!.state, 3);

      const wpId = '00000000-0000-4000-8000-000000000002';
      await db.widgetPositionsDao.upsert(WidgetPositionsCompanion.insert(
        id: wpId,
        linkedId: '00000000-0000-4000-8000-000000000003',
        posX: const Value(200),
        posY: const Value(400),
      ));
      await db.widgetPositionsDao.updatePosition(wpId, 350, 600, 1);
      final wp = await (db.select(db.widgetPositions)
            ..where((t) => t.id.equals(wpId)))
          .getSingle();
      expect(wp.posX, 350);
      expect(wp.posY, 600);
      expect(wp.monitorIndex, 1);
    });

    test('NotesDao soft-delete and 30-day trash purge logic', () async {
      const noteId = '00000000-0000-4000-8000-000000000004';
      await db.notesDao.upsert(NotesCompanion.insert(
        id: noteId,
        title: const Value('Delete me'),
        trashedAt: Value(DateTime.now().subtract(const Duration(days: 31))),
        isTrashed: const Value(true),
      ));

      final deleted = await db.notesDao.purgeOldTrash();
      expect(deleted, greaterThanOrEqualTo(1));
      expect(await db.notesDao.getById(noteId), isNull);
    });
  });

  group('Stage 2 - Notes & Tasks UI Integration', () {
    testWidgets('navigates to Notes and Tasks and creates SQLite-backed items',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = _makeTestDb();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hasDatabaseProvider.overrideWithValue(true),
            databaseProvider.overrideWithValue(db),
          ],
          child: const MxcroDeskApp(),
        ),
      );
      await _pumpTransition(tester);

      // Navigate to Notes tab
      await tester.tap(find.text('Notes'));
      await _pumpTransition(tester);
      expect(find.byType(NotesScreen), findsOneWidget);
      expect(find.text('No notes yet'), findsOneWidget);

      // Navigate to Tasks tab & Quick-Add via NLP
      await tester.tap(find.text('Tasks'));
      await _pumpTransition(tester);
      expect(find.byType(TasksScreen), findsOneWidget);

      await tester.enterText(
        find.byType(TextField).first,
        'Backup wallet tomorrow 8pm !high #crypto',
      );
      await _pumpTransition(tester, 150);
      await tester.tap(find.text('Add'));
      await _pumpTransition(tester);

      expect(find.text('Backup wallet'), findsOneWidget);
      expect(find.text('#crypto'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      db.close().ignore();
    }, timeout: const Timeout(Duration(seconds: 15)));
  });
}
