// test/stage7_suite_test.dart
// Stage 7 Comprehensive Verification Suite:
//   - Voice Memos Studio + Zero-Load VoiceMemosAdapter (stops recording on module OFF)
//   - Browser-Style Open-Note Tabs + Split-Screen Dual-Note Editor
//   - Drag-and-Drop Task Reordering persistence in SQLite
//   - ScreenCapture Frame Burst toggle + Interactive Hotkey Key-Recorder Dialog
//   - Supabase Password Auth + Delta Pull + HTTP 540 Pause Detection against mock HttpServer

import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mxcro_desk/core/l10n/app_strings.dart';
import 'package:mxcro_desk/core/modules/feature_module.dart';
import 'package:mxcro_desk/core/theme/mxcro_theme.dart';
import 'package:mxcro_desk/core/utils/local_prefs.dart';
import 'package:mxcro_desk/data/db/database_provider.dart';
import 'package:mxcro_desk/data/db/mxcro_database.dart';
import 'package:mxcro_desk/features/capture/screen_capture_screen.dart';
import 'package:mxcro_desk/features/continuity/cloud_sync_engine.dart';
import 'package:mxcro_desk/features/continuity/lan_sync_engine.dart';
import 'package:mxcro_desk/features/desktop_widgets/desktop_widgets_screen.dart';
import 'package:mxcro_desk/features/notes/note_editor_screen.dart';
import 'package:mxcro_desk/features/notes/notes_notifier.dart';
import 'package:mxcro_desk/features/settings/feature_modules_screen.dart';
import 'package:mxcro_desk/features/tasks/tasks_notifier.dart';
import 'package:mxcro_desk/features/tasks/tasks_screen.dart';
import 'package:mxcro_desk/features/vault/vault_lock.dart';
import 'package:mxcro_desk/features/voice_memos/voice_memos_screen.dart';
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

MxcroDatabase _makeTestDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return MxcroDatabase(NativeDatabase.memory(logStatements: false));
}

Future<void> _pumpTransition(WidgetTester tester, [int millis = 260]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: millis));
}

void main() {
  setUpAll(_ensureTestSqlite);

  group('Stage 7 - Voice Memos & Zero-Load Adapter', () {
    test('VoiceMemosNotifier records, stops on module OFF, and deletes memo',
        () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final reg = container.read(moduleRegistryProvider.notifier);
      final adapter = container.read(voiceMemosAdapterProvider);
      await reg.registerAdapter(FeatureModuleId.voiceMemos, adapter);
      await reg.toggleModule(FeatureModuleId.voiceMemos, true);
      expect(adapter.isLoaded, isTrue);

      final voice = container.read(voiceMemosProvider.notifier);
      await voice.startRecording();
      expect(container.read(voiceMemosProvider).isRecording, isTrue);

      // Disabling Voice Memos module stops active recording and unloads cleanly.
      await reg.toggleModule(FeatureModuleId.voiceMemos, false);
      expect(adapter.isLoaded, isFalse);
      expect(container.read(voiceMemosProvider).isRecording, isFalse);
      expect(container.read(voiceMemosProvider).items.length, 1);

      await voice.deleteMemo(container.read(voiceMemosProvider).items.first.id);
      expect(container.read(voiceMemosProvider).items, isEmpty);
    });

    testWidgets('VoiceMemosScreen renders recorder and waveform cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: MxcroTheme.light(),
            home: const VoiceMemosScreen(),
          ),
        ),
      );
      await _pumpTransition(tester);

      expect(find.text('Voice Memos Studio'), findsOneWidget);
      expect(find.text('Record Memo'), findsOneWidget);
    });
  });

  group('Stage 7 - Workspace Note Tabs & Split-Screen Dual Editor', () {
    test('OpenNoteTabsNotifier opens tabs cleanly and switches on close', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final tabs = container.read(openNoteTabsProvider.notifier);
      tabs.ensureOpen('note-a');
      tabs.ensureOpen('note-b');
      tabs.ensureOpen('note-a'); // Deduped
      expect(container.read(openNoteTabsProvider), ['note-a', 'note-b']);

      final next = tabs.closeTab('note-b', currentActiveId: 'note-b');
      expect(next, 'note-a');
      expect(container.read(openNoteTabsProvider), ['note-a']);
    });

    testWidgets('NoteEditorScreen toggles Split Reference Note pane',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = _makeTestDb();
      const id1 = '11111111-1111-4111-8111-111111111111';
      const id2 = '22222222-2222-4222-8222-222222222222';
      await db.notesDao.upsert(
        NotesCompanion.insert(id: id1, title: const Value('Primary Spec')),
      );
      await db.notesDao.upsert(
        NotesCompanion.insert(id: id2, title: const Value('Reference Notes')),
      );

      final container = ProviderContainer(
        overrides: [
          hasDatabaseProvider.overrideWithValue(true),
          databaseProvider.overrideWithValue(db),
        ],
      );
      container.read(activeNoteIdProvider.notifier).select(id1);
      await container.read(noteEditorProvider.notifier).openNote(id1);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: MxcroTheme.light(),
            home: const NoteEditorScreen(),
          ),
        ),
      );
      await _pumpTransition(tester);

      expect(find.byTooltip('Split Dual Note'), findsOneWidget);
      await tester.tap(find.byTooltip('Split Dual Note'));
      await _pumpTransition(tester);
      expect(find.text('Split Reference Note'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump(const Duration(milliseconds: 50));
      db.close().ignore();
    });
  });

  group('Stage 7 - Hotkey Recorder, Tasks Reorder, Snipper & Cloud Sync', () {
    testWidgets('FeatureModulesScreen opens Hotkey Key-Recorder dialog',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: MxcroTheme.light(),
            home: const Scaffold(body: FeatureModulesScreen()),
          ),
        ),
      );
      await _pumpTransition(tester);

      final chip = find.text('Quick Note');
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await _pumpTransition(tester);

      expect(find.text('Rebind: Quick Note'), findsOneWidget);
      expect(find.text('Save Shortcut'), findsOneWidget);
    });

    test('TasksNotifier.reorder updates persistent sortOrder in SQLite',
        () async {
      final db = _makeTestDb();
      addTearDown(db.close);

      const t1 = 'aaaa0000-0000-4000-8000-000000000001';
      const t2 = 'aaaa0000-0000-4000-8000-000000000002';
      await db.tasksDao.upsert(
        TasksCompanion.insert(id: t1, title: 'First', sortOrder: const Value(0)),
      );
      await db.tasksDao.upsert(
        TasksCompanion.insert(id: t2, title: 'Second', sortOrder: const Value(1)),
      );

      final container = ProviderContainer(
        overrides: [
          hasDatabaseProvider.overrideWithValue(true),
          databaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      await container.read(tasksNotifierProvider.notifier).reorder([t2, t1]);
      final ordered = await db.tasksDao.watchAll(includeCompleted: true).first;
      expect(ordered.map((t) => t.id).toList(), [t2, t1]);
    });

    testWidgets('TasksScreen renders drag handles inside SliverReorderableList',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = _makeTestDb();
      await db.tasksDao.upsert(
        TasksCompanion.insert(
          id: 'bbbb0000-0000-4000-8000-000000000001',
          title: 'Draggable Task',
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hasDatabaseProvider.overrideWithValue(true),
            databaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: MxcroTheme.light(),
            home: const Scaffold(body: TasksScreen()),
          ),
        ),
      );
      await _pumpTransition(tester);

      expect(find.byType(SliverReorderableList), findsOneWidget);
      expect(find.text('Draggable Task'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      db.close().ignore();
    });

    testWidgets('ScreenCaptureScreen toggles Burst Recorder cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: MxcroTheme.light(),
            home: const ScreenCaptureScreen(),
          ),
        ),
      );
      await _pumpTransition(tester);

      await tester.tap(find.text('Frame Burst'));
      await _pumpTransition(tester);
      expect(find.text('Stop Burst'), findsOneWidget);

      await tester.tap(find.text('Stop Burst'));
      await _pumpTransition(tester);
      expect(find.text('Frame Burst'), findsOneWidget);
    });

    test(
        'CloudSyncNotifier authenticates, pulls deltas, and detects HTTP 540 pause',
        () async {
      final prevOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = prevOverrides);

      final db = _makeTestDb();
      addTearDown(db.close);

      var simulatePaused = false;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      server.listen((req) async {
        if (simulatePaused) {
          req.response
            ..statusCode = 540
            ..write('Project paused due to inactivity')
            ..close();
          return;
        }
        if (req.uri.path.endsWith('/auth/v1/token')) {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({'access_token': 'jwt_test_123'}))
            ..close();
          return;
        }
        if (req.uri.path.endsWith('/rest/v1/sync_deltas')) {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(jsonEncode([
              {
                'id': 'delta-1',
                'entity_type': 'note',
                'entity_id': 'cccc0000-0000-4000-8000-000000000001',
                'payload': {
                  'id': 'cccc0000-0000-4000-8000-000000000001',
                  'title': 'Cloud Pulled Note',
                  'rawText': 'Synced via JWT pull',
                  'updatedAtMs': DateTime(2026, 2, 1).millisecondsSinceEpoch,
                },
              }
            ]))
            ..close();
          return;
        }
        req.response
          ..statusCode = 404
          ..close();
      });

      final container = ProviderContainer(
        overrides: [
          hasDatabaseProvider.overrideWithValue(true),
          databaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      final cloud = container.read(cloudSyncProvider.notifier);
      cloud.configure(
        projectUrl: 'http://127.0.0.1:${server.port}',
        anonKey: 'anon-key',
      );

      final loggedIn = await cloud.signInWithPassword(
        email: 'dev@mxcro.app',
        password: 'secret',
      );
      expect(loggedIn, isTrue);
      expect(container.read(cloudSyncProvider).userJwt, 'jwt_test_123');

      final merged = await cloud.pullDeltas();
      expect(merged, 1);
      final pulled =
          await db.notesDao.getById('cccc0000-0000-4000-8000-000000000001');
      expect(pulled?.title, 'Cloud Pulled Note');

      simulatePaused = true;
      await cloud.pullDeltas();
      expect(container.read(cloudSyncProvider).isProjectPaused, isTrue);
    });

    testWidgets(
        'DesktopWidgetsScreen Pin Quick Widget spawns & persists Lock + Always-On-Top',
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
          child: MaterialApp(
            theme: MxcroTheme.light(),
            home: const DesktopWidgetsScreen(),
          ),
        ),
      );
      await _pumpTransition(tester);

      await tester.tap(find.text('Pin Quick Widget'));
      await _pumpTransition(tester);

      final rows = await db.select(db.widgetPositions).get();
      expect(rows.length, 1);
      expect(rows.first.layerMode, 'always_on_top');
      expect(rows.first.isLocked, isFalse);

      await tester.tap(find.text('Lock'));
      await _pumpTransition(tester);

      final updated = await db.select(db.widgetPositions).get();
      expect(updated.first.isLocked, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      db.close().ignore();
    });

    test('LocalPrefs persists theme, Tamil locale, modules & custom Vault PINs',
        () async {
      final tmpDir = Directory.systemTemp.createTempSync('mxcro_prefs_');
      final prefsFile = File('${tmpDir.path}\\prefs.json');
      LocalPrefs.resetForTest(prefsFile);
      addTearDown(() {
        LocalPrefs.resetForTest(null);
        if (tmpDir.existsSync()) tmpDir.deleteSync(recursive: true);
      });

      final c1 = ProviderContainer();
      c1.read(themePreferenceProvider.notifier).setPreference(MxcroThemePreference.light);
      c1.read(appLanguageProvider.notifier).setLanguage(AppLanguage.ta);
      await c1
          .read(moduleRegistryProvider.notifier)
          .toggleModule(FeatureModuleId.voiceMemos, true);
      c1.read(vaultLockProvider.notifier).configurePins(
            primary: '4321',
            panic: '8888',
          );
      await Future<void>.delayed(const Duration(milliseconds: 40));
      c1.dispose();

      // Simulate cold restart by resetting in-memory cache pointing to same file
      LocalPrefs.resetForTest(prefsFile);
      final c2 = ProviderContainer();
      addTearDown(c2.dispose);
      expect(c2.read(themePreferenceProvider), MxcroThemePreference.light);
      expect(c2.read(appLanguageProvider), AppLanguage.ta);
      expect(
        c2.read(moduleRegistryProvider).isEnabled(FeatureModuleId.voiceMemos),
        isTrue,
      );
      expect(c2.read(vaultLockProvider).primaryPin, '4321');
      expect(c2.read(vaultLockProvider).panicPin, '8888');
    });

    test('LanSyncEngine supports Ring Peer & Universal Clipboard Push over WS',
        () async {
      final hostContainer = ProviderContainer();
      final peerContainer = ProviderContainer();
      addTearDown(hostContainer.dispose);
      addTearDown(peerContainer.dispose);

      final hostEngine = hostContainer.read(lanSyncProvider.notifier);
      final port = await hostEngine.startHost(preferredPort: 0);
      addTearDown(hostEngine.stopHost);

      final peerEngine = peerContainer.read(lanSyncProvider.notifier);
      final okRing = await peerEngine.ringPeer('127.0.0.1', port);
      expect(okRing, isTrue);

      final okClip =
          await peerEngine.pushClipboardToPeer('127.0.0.1', port, 'Shared snippet');
      expect(okClip, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(hostContainer.read(lanSyncProvider).transferredItems, greaterThanOrEqualTo(1));
    });

    test('CloudSyncNotifier exports JSON + Markdown & restores losslessly',
        () async {
      final srcDb = _makeTestDb();
      final dstDb = _makeTestDb();
      addTearDown(srcDb.close);
      addTearDown(dstDb.close);

      const noteId = 'dddd0000-0000-4000-8000-000000000001';
      await srcDb.notesDao.upsert(
        NotesCompanion.insert(
          id: noteId,
          title: const Value('Portable Backup Spec'),
          rawText: const Value('Markdown content saved locally'),
          updatedAt: Value(DateTime(2026, 5, 1)),
        ),
      );

      final srcContainer = ProviderContainer(
        overrides: [
          hasDatabaseProvider.overrideWithValue(true),
          databaseProvider.overrideWithValue(srcDb),
        ],
      );
      final dstContainer = ProviderContainer(
        overrides: [
          hasDatabaseProvider.overrideWithValue(true),
          databaseProvider.overrideWithValue(dstDb),
        ],
      );
      addTearDown(srcContainer.dispose);
      addTearDown(dstContainer.dispose);

      final jsonPath =
          await srcContainer.read(cloudSyncProvider.notifier).exportOfflineBackup();
      expect(File(jsonPath).existsSync(), isTrue);

      final restored = await dstContainer
          .read(cloudSyncProvider.notifier)
          .importOfflineBackup(jsonPath);
      expect(restored, 1);

      final importedNote = await dstDb.notesDao.getById(noteId);
      expect(importedNote?.title, 'Portable Backup Spec');
    });
  });
}
