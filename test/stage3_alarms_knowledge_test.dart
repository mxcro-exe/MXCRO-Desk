// test/stage3_alarms_knowledge_test.dart
// Stage 3 verification suite:
//   1. Anti-Snooze Challenge generation & verification (math, phrase, shake)
//   2. Android OEM Vendor classification (Xiaomi, Oppo, Vivo, Samsung, Generic)
//   3. KnowledgeUtils ([[Wiki-Links]], backlinks, Q:/A: flashcards, graph, word stats)
//   4. Self-destruct note expiry purge & title lookup
//   5. AlarmsScreen scheduling, 6 bundled tones, & AlarmRingingDialog Challenge Gate
//   6. Zero-Load gate hiding Knowledge Graph & Flashcards + Flashcard flip UI

import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mxcro_desk/app/app.dart';
import 'package:mxcro_desk/core/modules/feature_module.dart';
import 'package:mxcro_desk/core/utils/app_assets.dart';
import 'package:mxcro_desk/data/db/database_provider.dart';
import 'package:mxcro_desk/data/db/mxcro_database.dart';
import 'package:mxcro_desk/data/repositories/notes_repository.dart';
import 'package:mxcro_desk/features/alarms/alarm_ringing_dialog.dart';
import 'package:mxcro_desk/features/alarms/alarms_notifier.dart';
import 'package:mxcro_desk/features/alarms/alarms_screen.dart';
import 'package:mxcro_desk/features/notes/flashcards_screen.dart';
import 'package:mxcro_desk/features/notes/knowledge_utils.dart';
import 'package:sqlite3/open.dart';

void _ensureTestSqlite() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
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

Future<void> _pumpTransition(WidgetTester tester, [int millis = 300]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: millis));
}

void main() {
  setUpAll(_ensureTestSqlite);

  group('Stage 3 - Anti-Snooze & OEM Classifier', () {
    test('generates and verifies math, phrase, and shake challenges', () {
      final mathC = AntiSnoozeGenerator.create('math', seed: 7);
      expect(mathC.prompt, contains('+'));
      expect(mathC.verifyAnswer('9999'), isFalse);
      expect(mathC.verifyAnswer(mathC.expectedAnswer), isTrue);

      final phraseC = AntiSnoozeGenerator.create('phrase', seed: 1);
      expect(phraseC.verifyAnswer('wrong'), isFalse);
      expect(
        phraseC.verifyAnswer(phraseC.expectedAnswer.toLowerCase()),
        isTrue,
      );

      final shakeC = AntiSnoozeGenerator.create('shake');
      expect(shakeC.verifyAnswer('', shakeCount: 4), isFalse);
      expect(shakeC.verifyAnswer('', shakeCount: 10), isTrue);
    });

    test('classifies major Android OEM manufacturers accurately', () {
      expect(
        OemDiagnostics.classifyVendor('Xiaomi', 'Redmi'),
        AndroidOemVendor.xiaomi,
      );
      expect(
        OemDiagnostics.classifyVendor('OPPO', 'realme'),
        AndroidOemVendor.oppo,
      );
      expect(
        OemDiagnostics.classifyVendor('vivo', 'iQOO'),
        AndroidOemVendor.vivo,
      );
      expect(
        OemDiagnostics.classifyVendor('samsung', 'Galaxy'),
        AndroidOemVendor.samsung,
      );
      expect(
        OemDiagnostics.classifyVendor('Google', 'Pixel'),
        AndroidOemVendor.generic,
      );
    });
  });

  group('Stage 3 - Knowledge Utils & Self-Destruct DB', () {
    test('extracts wiki-links, flashcards, graph edges & word stats', () {
      final now = DateTime.now();
      final noteA = Note(
        id: '00000000-0000-4000-8000-0000000000a1',
        title: 'Trading Plan',
        blocksJson: '[]',
        rawText: 'See [[Risk Rules]] before NY open.\nQ: Max risk?\nA: 1% per trade',
        tagsJson: '[]',
        isPinned: false,
        isArchived: false,
        isTrashed: false,
        folderPath: '',
        wikiLinksJson: '[]',
        versionHistoryJson: '[]',
        createdAt: now,
        updatedAt: now,
      );
      final noteB = Note(
        id: '00000000-0000-4000-8000-0000000000b1',
        title: 'Risk Rules',
        blocksJson: '[]',
        rawText: 'Never widen stop loss.',
        tagsJson: '[]',
        isPinned: false,
        isArchived: false,
        isTrashed: false,
        folderPath: '',
        wikiLinksJson: '[]',
        versionHistoryJson: '[]',
        createdAt: now,
        updatedAt: now,
      );

      expect(KnowledgeUtils.extractWikiLinks(noteA.rawText), ['Risk Rules']);
      final backlinks = KnowledgeUtils.findBacklinks(noteB, [noteA, noteB]);
      expect(backlinks.map((n) => n.id), [noteA.id]);

      final cards = KnowledgeUtils.extractFlashcards([noteA, noteB]);
      expect(cards.length, 1);
      expect(cards.first.question, 'Max risk?');
      expect(cards.first.answer, '1% per trade');

      final graph = KnowledgeUtils.buildKnowledgeGraph([noteA, noteB]);
      expect(graph.nodes.length, 2);
      expect(graph.edges.length, 1);
      expect(graph.edges.first.fromId, noteA.id);
      expect(graph.edges.first.toId, noteB.id);

      final stats = KnowledgeUtils.computeStats(noteA.rawText);
      expect(stats.words, greaterThan(5));
      expect(stats.readingMinutes, 1);
    });

    test('purges expired self-destructing notes cleanly', () async {
      final db = _makeTestDb();
      final repo = NotesRepository(db.notesDao);
      final expiredId = await repo.create(title: 'Ephemeral');
      await repo.update(
        expiredId,
        selfDestructAt: DateTime.now()
            .subtract(const Duration(minutes: 1))
            .millisecondsSinceEpoch,
      );
      final activeId = await repo.create(title: 'Persistent');

      final purged = await repo.purgeExpiredSelfDestruct();
      expect(purged, 1);
      expect(await repo.getById(expiredId), isNull);
      expect(await repo.findByTitle('Persistent'), isNotNull);
      expect((await repo.findByTitle('Persistent'))!.id, activeId);

      await db.close();
    });
  });

  group('Stage 3 - Alarms UI, Challenges & Knowledge Graph Zero-Load Gate', () {
    testWidgets(
        'AlarmsScreen renders 6 tones, schedules alarm, and Challenge Gate enforces solution',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 960);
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

      // Navigate to Tasks -> Alarms
      await tester.tap(find.text('Tasks'));
      await _pumpTransition(tester, 350);
      await tester.tap(find.text('Alarms'));
      await _pumpTransition(tester, 500);

      expect(find.byType(AlarmsScreen), findsOneWidget);
      for (final (_, label, _) in MxcroAssets.alarmTones) {
        expect(find.text(label), findsOneWidget);
      }

      // Schedule an alarm with Shake challenge
      await tester.enterText(
        find.descendant(
          of: find.byType(AlarmsScreen),
          matching: find.byType(TextField),
        ),
        'XAU/USD Alert',
      );
      await _pumpTransition(tester, 100);
      await tester.tap(find.text('Shake / Tap'));
      await _pumpTransition(tester, 150);
      await tester.tap(find.text('Set Alarm'));
      await _pumpTransition(tester, 300);

      expect(find.text('XAU/USD Alert'), findsOneWidget);

      // Test firing ringing dialog with shake challenge gate
      await tester.tap(find.text('Test Fire'));
      await _pumpTransition(tester, 450);
      expect(find.byType(AlarmRingingDialog), findsOneWidget);

      // Dismiss should be blocked before 10 taps
      await tester.tap(find.text('Mark Done'));
      await _pumpTransition(tester, 120);
      expect(
        find.text('Solve the anti-snooze challenge first.'),
        findsOneWidget,
      );

      // Complete 10 taps -> unlocked!
      for (var i = 0; i < 10; i++) {
        await tester.tap(find.textContaining('Tap Energy Pad'));
        await tester.pump();
      }
      await _pumpTransition(tester, 120);
      expect(find.text('Unlocked (10/10)'), findsOneWidget);

      await tester.tap(find.text('Mark Done'));
      await _pumpTransition(tester);
      expect(find.byType(AlarmRingingDialog), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      db.close().ignore();
    });

    testWidgets(
        'Zero-Load Gate hides Graph & Flashcards when off, opens Flashcards when on',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = _makeTestDb();
      final repo = NotesRepository(db.notesDao);
      await repo.create(
        title: 'Flutter Notes',
        rawText: 'Q: What is Impeller?\nA: Flutter deterministic GPU renderer',
      );

      final container = ProviderContainer(
        overrides: [
          hasDatabaseProvider.overrideWithValue(true),
          databaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      // Turn Knowledge Graph OFF first
      await container
          .read(moduleRegistryProvider.notifier)
          .toggleModule(FeatureModuleId.knowledgeGraph, false);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MxcroDeskApp(),
        ),
      );
      await _pumpTransition(tester);

      await tester.tap(find.text('Notes'));
      await _pumpTransition(tester);
      expect(find.text('Knowledge Graph'), findsNothing);
      expect(find.text('Flashcards'), findsNothing);

      // Enable Knowledge Graph -> entry points appear immediately
      await container
          .read(moduleRegistryProvider.notifier)
          .toggleModule(FeatureModuleId.knowledgeGraph, true);
      await _pumpTransition(tester);
      expect(find.text('Knowledge Graph'), findsOneWidget);
      expect(find.text('Flashcards'), findsOneWidget);

      // Open Flashcards & flip card
      await tester.tap(find.text('Flashcards'));
      await _pumpTransition(tester, 500);
      expect(find.byType(FlashcardsScreen), findsOneWidget);
      expect(find.text('What is Impeller?'), findsOneWidget);

      await tester.tap(find.text('What is Impeller?'));
      await _pumpTransition(tester);
      expect(find.text('Flutter deterministic GPU renderer'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      db.close().ignore();
    });
  });
}
