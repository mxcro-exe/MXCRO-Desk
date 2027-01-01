// test/stage4_5_6_suite_test.dart
// Comprehensive Verification Suite for Stages 4, 5, and 6:
//   - Stage 4: Global Hotkeys & Conflict Detector, Pinned Desktop Widgets DB + Zero-Load Adapter,
//              Lazy OCR/QR Analyzer, Clipboard History DAO & Pin/Clear Retention
//   - Stage 5: Vibe-Coder Offline Tools (Prompts, JSON, JWT, Regex, Snippets, Vault Encryption),
//              Pomodoro Notifier State, Vault Lock + Panic Decoy PIN Mode, UI smoke tests
//   - Stage 6: Live Loopback WebSocket LAN Delta Sync (LWW merge), Supabase Outbox & Backup Export,
//              Full Module Lifecycle Zero-Load Unload verification

import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mxcro_desk/core/hotkeys/hotkey_registry.dart';
import 'package:mxcro_desk/core/modules/feature_module.dart';
import 'package:mxcro_desk/core/theme/mxcro_theme.dart';
import 'package:mxcro_desk/data/db/database_provider.dart';
import 'package:mxcro_desk/data/db/mxcro_database.dart';
import 'package:mxcro_desk/features/capture/lazy_ocr_qr_engine.dart';
import 'package:mxcro_desk/features/continuity/cloud_sync_engine.dart';
import 'package:mxcro_desk/features/continuity/continuity_screen.dart';
import 'package:mxcro_desk/features/continuity/lan_sync_engine.dart';
import 'package:mxcro_desk/features/desktop_widgets/desktop_widgets_screen.dart';
import 'package:mxcro_desk/features/vault/vault_lock.dart';
import 'package:mxcro_desk/features/vibe_coder/pomodoro_notifier.dart';
import 'package:mxcro_desk/features/vibe_coder/vibe_coder_screen.dart';
import 'package:mxcro_desk/features/vibe_coder/vibe_coder_tools.dart';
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

Future<void> _pumpTransition(WidgetTester tester, [int millis = 280]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: millis));
}

void main() {
  setUpAll(_ensureTestSqlite);

  group('Stage 4 - Hotkeys, Desktop Widgets, Lazy OCR/QR & Clipboard', () {
    test('HotkeyRegistryNotifier detects shortcut collisions & rebinds',
        () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final reg = container.read(hotkeyRegistryProvider.notifier);
      final conflict = reg.findConflict(
        HotkeyActionId.quickNote,
        HotkeyActionId.quickReminder.defaultModifiers,
        HotkeyActionId.quickReminder.defaultVk,
      );
      expect(conflict, HotkeyActionId.quickReminder);

      final rejected = await reg.rebind(
        HotkeyActionId.quickNote,
        modifiers: HotkeyActionId.quickReminder.defaultModifiers,
        vk: HotkeyActionId.quickReminder.defaultVk,
        label: 'Ctrl + Alt + R',
      );
      expect(rejected, isFalse);
      expect(
        container
            .read(hotkeyRegistryProvider)[HotkeyActionId.quickNote]!
            .hasConflict,
        isTrue,
      );

      final ok = await reg.rebind(
        HotkeyActionId.quickNote,
        modifiers: Win32Modifiers.ctrl | Win32Modifiers.shift,
        vk: 0x4E,
        label: 'Ctrl + Shift + N',
      );
      expect(ok, isTrue);
      expect(
        container.read(hotkeyRegistryProvider)[HotkeyActionId.quickNote]!.label,
        'Ctrl + Shift + N',
      );
    });

    test('WidgetPositionsDao persists (x, y), lock state, and layerMode',
        () async {
      final db = _makeTestDb();
      addTearDown(db.close);

      const wid = '11111111-1111-1111-1111-111111111111';
      await db.widgetPositionsDao.upsert(
        WidgetPositionsCompanion.insert(
          id: wid,
          widgetType: const Value('task'),
          linkedId: '22222222-2222-2222-2222-222222222222',
          posX: const Value(120),
          posY: const Value(240),
        ),
      );
      await db.widgetPositionsDao.updatePosition(wid, 640, 320, 1);
      await db.widgetPositionsDao.setLocked(wid, true);
      await db.widgetPositionsDao.setLayerMode(wid, 'topmost');

      final rows = await db.widgetPositionsDao.watchAll().first;
      expect(rows.length, 1);
      expect(rows.first.posX, 640);
      expect(rows.first.posY, 320);
      expect(rows.first.monitorIndex, 1);
      expect(rows.first.isLocked, isTrue);
      expect(rows.first.layerMode, 'topmost');

      await db.widgetPositionsDao.deleteWidget(wid);
      expect(await db.widgetPositionsDao.watchAll().first, isEmpty);
    });

    test('ClipboardDao retains pinned items when clearing unpinned entries',
        () async {
      final db = _makeTestDb();
      addTearDown(db.close);

      const clip1 = '33333333-3333-3333-3333-333333333331';
      const clip2 = '33333333-3333-3333-3333-333333333332';

      await db.clipboardDao.addEntry(
        ClipboardEntriesCompanion.insert(
          id: clip1,
          content: const Value('https://mxcro.dev/api'),
          createdAt: Value(DateTime(2026, 1, 1)),
        ),
      );
      await db.clipboardDao.addEntry(
        ClipboardEntriesCompanion.insert(
          id: clip2,
          content: const Value('Bearer secret-token'),
          isPinned: const Value(true),
          createdAt: Value(DateTime(2026, 1, 2)),
        ),
      );

      await db.clipboardDao.clearUnpinned();
      final remaining = await db.clipboardDao.watchRecent().first;
      expect(remaining.length, 1);
      expect(remaining.first.id, clip2);
      expect(remaining.first.isPinned, isTrue);
    });

    test('LazyOcrQrEngine.analyzeText extracts URLs & uppercase HEX colors',
        () {
      final res = LazyOcrQrEngine.analyzeText(
        'Deploy to https://supabase.co/dashboard with accent #007aff and #30D158.',
      );
      expect(res.detectedUrls, ['https://supabase.co/dashboard']);
      expect(res.detectedHexColors, ['#007AFF', '#30D158']);
    });
  });

  group('Stage 5 - Vibe-Coder Suite, Pomodoro, Vault Lock & Panic Mode', () {
    test(
        'VibeCoderTools formats JSON, decodes JWT, expands variables & snippets',
        () {
      // Prompt variables & compilation
      const tpl = 'Review {{lang}} code for {{goal}} using {{lang}} idioms.';
      expect(VibeCoderTools.extractPromptVars(tpl), ['lang', 'goal']);
      expect(
        VibeCoderTools.compilePrompt(tpl, {'lang': 'Dart'}),
        'Review Dart code for {{goal}} using Dart idioms.',
      );

      // JSON format / minify
      const compact = '{"a":1,"b":[true,false]}';
      final pretty = VibeCoderTools.formatJson(compact);
      expect(pretty, contains('\n  "a": 1'));
      expect(VibeCoderTools.minifyJson(pretty), compact);

      // JWT decode
      final header = base64Url
          .encode(utf8.encode('{"alg":"HS256","typ":"JWT"}'))
          .replaceAll('=', '');
      final payload = base64Url
          .encode(utf8.encode('{"sub":"mxcro","exp":1893456000}'))
          .replaceAll('=', '');
      final jwt = VibeCoderTools.decodeJwt('$header.$payload.sig');
      expect(jwt.headerJson, contains('"HS256"'));
      expect(jwt.payloadJson, contains('"mxcro"'));
      expect(jwt.expiresAt, isNotNull);

      // Regex + Text snippets
      final matches = VibeCoderTools.runRegex(r'#\w+', 'Fix #bug and #ui');
      expect(matches.map((m) => m.value).toList(), ['#bug', '#ui']);
      expect(
        VibeCoderTools.applyTextSnippets('Run //log', {'//log': 'debugPrint'}),
        'Run debugPrint',
      );
    });

    test('VibeCoderTools encryptSecret/decryptSecret rejects wrong passphrase',
        () {
      const secret = 'mxcro_demo_token_998877';
      final cipher = VibeCoderTools.encryptSecret(secret, 'alpha-pass');
      expect(cipher, isNot(contains(secret)));
      expect(VibeCoderTools.decryptSecret(cipher, 'alpha-pass'), secret);
      expect(
        () => VibeCoderTools.decryptSecret(cipher, 'wrong-pass'),
        throwsFormatException,
      );
    });

    test('PomodoroNotifier start/pause/reset & ModuleLifecycle unload',
        () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final reg = container.read(moduleRegistryProvider.notifier);
      final adapter = container.read(pomodoroModuleAdapterProvider);
      await reg.registerAdapter(FeatureModuleId.pomodoroFocus, adapter);
      await reg.toggleModule(FeatureModuleId.pomodoroFocus, true);
      expect(adapter.isLoaded, isTrue);

      final pomo = container.read(pomodoroProvider.notifier);
      pomo.reset(minutes: 15);
      expect(container.read(pomodoroProvider).formattedClock, '15:00');
      pomo.start();
      expect(container.read(pomodoroProvider).isRunning, isTrue);

      // Zero-load unload must pause ticker and unload adapter cleanly.
      await reg.toggleModule(FeatureModuleId.pomodoroFocus, false);
      expect(adapter.isLoaded, isFalse);
      expect(container.read(pomodoroProvider).isRunning, isFalse);
    });

    test('VaultLockNotifier normal PIN vs panic decoy PIN vs invalid PIN', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final vault = container.read(vaultLockProvider.notifier);
      vault.configurePins(primary: '1357', panic: '9999');
      vault.lock();
      expect(container.read(vaultLockProvider).isLocked, isTrue);

      expect(vault.unlockWithPin('0000'), isFalse);
      expect(container.read(vaultLockProvider).isLocked, isTrue);

      expect(vault.unlockWithPin('9999'), isTrue);
      expect(container.read(vaultLockProvider).isLocked, isFalse);
      expect(container.read(vaultLockProvider).isPanicDecoyMode, isTrue);

      vault.lock();
      expect(vault.unlockWithPin('1357'), isTrue);
      expect(container.read(vaultLockProvider).isPanicDecoyMode, isFalse);
    });

    testWidgets(
        'VibeCoderScreen hides .env Secrets tab immediately in Panic Decoy Mode',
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
            home: const Scaffold(body: VibeCoderScreen()),
          ),
        ),
      );
      await _pumpTransition(tester);

      await tester.tap(find.text('.env Vault'));
      await _pumpTransition(tester);
      expect(find.text('No .env secrets stored in this workspace.'), findsNothing);

      final ctx = tester.element(find.byType(VibeCoderScreen));
      final container = ProviderScope.containerOf(ctx);
      final vault = container.read(vaultLockProvider.notifier);
      vault.lock();
      vault.unlockWithPin('0000'); // Default panic PIN
      await _pumpTransition(tester);

      expect(
        find.text('No .env secrets stored in this workspace.'),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      db.close().ignore();
    });
  });

  group('Stage 6 - Loopback LAN Sync, Cloud Outbox & Continuity UI', () {
    test(
        'LanSyncEngine exchanges LWW deltas between Host and Peer over WebSocket',
        () async {
      final hostDb = _makeTestDb();
      final peerDb = _makeTestDb();
      addTearDown(hostDb.close);
      addTearDown(peerDb.close);

      const noteId = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
      await hostDb.notesDao.upsert(
        NotesCompanion.insert(
          id: noteId,
          title: const Value('Host Older Draft'),
          rawText: const Value('old body'),
          updatedAt: Value(DateTime(2026, 1, 1, 10, 0)),
        ),
      );
      await peerDb.notesDao.upsert(
        NotesCompanion.insert(
          id: noteId,
          title: const Value('Phone Newer Edit'),
          rawText: const Value('fresh mobile note'),
          updatedAt: Value(DateTime(2026, 1, 1, 12, 0)),
        ),
      );

      final hostContainer = ProviderContainer(
        overrides: [
          hasDatabaseProvider.overrideWithValue(true),
          databaseProvider.overrideWithValue(hostDb),
        ],
      );
      final peerContainer = ProviderContainer(
        overrides: [
          hasDatabaseProvider.overrideWithValue(true),
          databaseProvider.overrideWithValue(peerDb),
        ],
      );
      addTearDown(hostContainer.dispose);
      addTearDown(peerContainer.dispose);

      final hostEngine = hostContainer.read(lanSyncProvider.notifier);
      final port = await hostEngine.startHost(preferredPort: 0);
      addTearDown(hostEngine.stopHost);
      expect(port, greaterThan(0));

      final peerEngine = peerContainer.read(lanSyncProvider.notifier);
      await peerEngine.syncWithPeer('127.0.0.1', port);

      // Give host WS handler a moment to commit LWW upsert into hostDb.
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final resolvedOnHost = await hostDb.notesDao.getById(noteId);
      expect(resolvedOnHost, isNotNull);
      expect(resolvedOnHost!.title, 'Phone Newer Edit');
      expect(resolvedOnHost.rawText, 'fresh mobile note');
    });

    test('CloudSyncNotifier queues deltas in SyncOutbox & marks synced cleanly',
        () async {
      final db = _makeTestDb();
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          hasDatabaseProvider.overrideWithValue(true),
          databaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      final cloud = container.read(cloudSyncProvider.notifier);
      await cloud.enqueueDelta(
        entityType: 'note',
        entityId: 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
        op: 'upsert',
        payload: {'title': 'Cloud Queue Test'},
      );

      final pending = await db.syncOutboxDao.getPending();
      expect(pending.length, 1);
      expect(pending.first.entityType, 'note');

      await db.syncOutboxDao.markSynced([pending.first.id]);
      expect(await db.syncOutboxDao.getPending(), isEmpty);
    });

    testWidgets(
        'DesktopWidgetsScreen & ContinuityScreen render cleanly inside ProviderScope',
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
            home: const Scaffold(body: DesktopWidgetsScreen()),
          ),
        ),
      );
      await _pumpTransition(tester);
      expect(find.textContaining('Desktop'), findsWidgets);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hasDatabaseProvider.overrideWithValue(true),
            databaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: MxcroTheme.light(),
            home: const Scaffold(body: ContinuityScreen()),
          ),
        ),
      );
      await _pumpTransition(tester);
      expect(find.textContaining('Sync'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      db.close().ignore();
    });
  });
}
