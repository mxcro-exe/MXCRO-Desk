// lib/features/continuity/cloud_sync_engine.dart
// Stage 6 Supabase Free-Tier Delta Sync Client (zero bulky SDK overhead):
//   - Queues offline edits in SyncOutbox (zero data loss)
//   - Detects Supabase Free Tier 7-day auto-pause (HTTP 540 / 503) & surfaces resume hint
//   - Full offline JSON + Markdown backup exporter

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/modules/feature_module.dart';
import '../../data/db/database_provider.dart';
import '../../data/db/mxcro_database.dart';
import 'lan_sync_engine.dart';

const _uuid = Uuid();

class CloudSyncState {
  const CloudSyncState({
    this.projectUrl = '',
    this.anonKey = '',
    this.userJwt,
    this.userEmail = '',
    this.isSyncing = false,
    this.isProjectPaused = false,
    this.statusMessage = 'Configure Supabase URL & Anon Key',
    this.lastSyncAt,
  });

  final String projectUrl;
  final String anonKey;
  final String? userJwt;
  final String userEmail;
  final bool isSyncing;
  final bool isProjectPaused;
  final String statusMessage;
  final DateTime? lastSyncAt;

  CloudSyncState copyWith({
    String? projectUrl,
    String? anonKey,
    String? userJwt,
    String? userEmail,
    bool? isSyncing,
    bool? isProjectPaused,
    String? statusMessage,
    DateTime? lastSyncAt,
  }) =>
      CloudSyncState(
        projectUrl: projectUrl ?? this.projectUrl,
        anonKey: anonKey ?? this.anonKey,
        userJwt: userJwt ?? this.userJwt,
        userEmail: userEmail ?? this.userEmail,
        isSyncing: isSyncing ?? this.isSyncing,
        isProjectPaused: isProjectPaused ?? this.isProjectPaused,
        statusMessage: statusMessage ?? this.statusMessage,
        lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      );
}

class CloudSyncNotifier extends Notifier<CloudSyncState> {
  @override
  CloudSyncState build() => const CloudSyncState();

  void configure({required String projectUrl, required String anonKey}) {
    state = state.copyWith(
      projectUrl: projectUrl.trim(),
      anonKey: anonKey.trim(),
      isProjectPaused: false,
      statusMessage: 'Ready to sync with Supabase Free Tier',
    );
  }

  Future<bool> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (state.projectUrl.isEmpty || state.anonKey.isEmpty) return false;
    state = state.copyWith(isSyncing: true);
    final client = HttpClient();
    try {
      final base = state.projectUrl.replaceAll(RegExp(r'/$'), '');
      final uri = Uri.parse('$base/auth/v1/token?grant_type=password');
      final req = await client.postUrl(uri);
      req.headers.set('apikey', state.anonKey);
      req.headers.set('Content-Type', 'application/json');
      req.write(jsonEncode({'email': email.trim(), 'password': password}));
      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();
      if (resp.statusCode == 540 || resp.statusCode == 503) {
        state = state.copyWith(
          isSyncing: false,
          isProjectPaused: true,
          statusMessage: 'Supabase Free Tier paused (7-day inactivity).',
        );
        return false;
      }
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final decoded = jsonDecode(body) as Map<String, dynamic>;
        final token = decoded['access_token'] as String?;
        state = state.copyWith(
          isSyncing: false,
          userJwt: token,
          userEmail: email.trim(),
          statusMessage: 'Signed in as ${email.trim()}',
        );
        return token != null && token.isNotEmpty;
      }
      state = state.copyWith(
        isSyncing: false,
        statusMessage: 'Auth failed (HTTP ${resp.statusCode})',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isSyncing: false,
        statusMessage: 'Offline — Auth deferred',
      );
      return false;
    } finally {
      client.close(force: true);
    }
  }

  Future<int> pullDeltas() async {
    if (!ref.read(hasDatabaseProvider) ||
        state.projectUrl.isEmpty ||
        state.anonKey.isEmpty) {
      return 0;
    }
    state = state.copyWith(isSyncing: true);
    final client = HttpClient();
    try {
      final base = state.projectUrl.replaceAll(RegExp(r'/$'), '');
      final uri = Uri.parse('$base/rest/v1/sync_deltas?select=*');
      final req = await client.getUrl(uri);
      req.headers.set('apikey', state.anonKey);
      req.headers.set(
        'Authorization',
        'Bearer ${state.userJwt ?? state.anonKey}',
      );
      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();
      if (resp.statusCode == 540 || resp.statusCode == 503) {
        state = state.copyWith(
          isSyncing: false,
          isProjectPaused: true,
          statusMessage: 'Supabase Free Tier paused (7-day inactivity).',
        );
        return 0;
      }
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final list = jsonDecode(body) as List<dynamic>;
        final notes = <Map<String, dynamic>>[];
        final tasks = <Map<String, dynamic>>[];
        for (final row in list) {
          if (row is! Map) continue;
          final payload = row['payload'];
          if (payload is! Map) continue;
          if (row['entity_type'] == 'note') {
            notes.add(Map<String, dynamic>.from(payload));
          } else if (row['entity_type'] == 'task') {
            tasks.add(Map<String, dynamic>.from(payload));
          }
        }
        final merged = await LanSyncEngine.mergeDeltaMap(
          ref.read(databaseProvider),
          {'notes': notes, 'tasks': tasks},
        );
        state = state.copyWith(
          isSyncing: false,
          lastSyncAt: DateTime.now(),
          statusMessage: 'Pulled & merged $merged cloud items.',
        );
        return merged;
      }
      state = state.copyWith(
        isSyncing: false,
        statusMessage: 'Pull failed (HTTP ${resp.statusCode}).',
      );
      return 0;
    } catch (_) {
      state = state.copyWith(isSyncing: false, statusMessage: 'Offline pull skipped.');
      return 0;
    } finally {
      client.close(force: true);
    }
  }

  /// Queues a local change in Drift SyncOutbox so nothing is lost offline/paused.
  Future<void> enqueueDelta({
    required String entityType,
    required String entityId,
    required String op,
    required Map<String, dynamic> payload,
  }) async {
    if (!ref.read(hasDatabaseProvider)) return;
    await ref.read(databaseProvider).syncOutboxDao.enqueue(
          SyncOutboxCompanion.insert(
            id: _uuid.v4(),
            entityType: entityType,
            entityId: entityId,
            op: op,
            payloadJson: Value(jsonEncode(payload)),
            createdAtMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<void> pushOutbox() async {
    if (!ref.read(hasDatabaseProvider)) return;
    if (state.projectUrl.isEmpty || state.anonKey.isEmpty) {
      state = state.copyWith(
        statusMessage: 'Enter Supabase Project URL and Anon Key first.',
      );
      return;
    }

    final dao = ref.read(databaseProvider).syncOutboxDao;
    final pending = await dao.getPending();
    if (pending.isEmpty) {
      state = state.copyWith(
        statusMessage: 'All local deltas already synced.',
        lastSyncAt: DateTime.now(),
      );
      return;
    }

    state = state.copyWith(isSyncing: true, isProjectPaused: false);
    final client = HttpClient();
    try {
      final base = state.projectUrl.replaceAll(RegExp(r'/$'), '');
      final uri = Uri.parse('$base/rest/v1/sync_deltas?on_conflict=id');
      final req = await client.postUrl(uri);
      req.headers.set('apikey', state.anonKey);
      req.headers.set('Authorization', 'Bearer ${state.userJwt ?? state.anonKey}');
      req.headers.set('Content-Type', 'application/json');
      req.headers.set('Prefer', 'resolution=merge-duplicates');
      req.write(jsonEncode([
        for (final row in pending)
          {
            'id': row.id,
            'entity_type': row.entityType,
            'entity_id': row.entityId,
            'op': row.op,
            'payload': jsonDecode(row.payloadJson),
            'created_at_ms': row.createdAtMs,
          },
      ]));

      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();

      if (resp.statusCode == 540 ||
          resp.statusCode == 503 ||
          body.toLowerCase().contains('paused')) {
        state = state.copyWith(
          isSyncing: false,
          isProjectPaused: true,
          statusMessage:
              'Supabase Free Tier paused (7-day inactivity). Outbox preserved locally (${pending.length} queued).',
        );
        return;
      }

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        await dao.markSynced([for (final r in pending) r.id]);
        state = state.copyWith(
          isSyncing: false,
          isProjectPaused: false,
          lastSyncAt: DateTime.now(),
          statusMessage: 'Synced ${pending.length} delta records.',
        );
      } else {
        state = state.copyWith(
          isSyncing: false,
          statusMessage: 'HTTP ${resp.statusCode}: queued safely in Outbox.',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isSyncing: false,
        statusMessage: 'Offline — ${pending.length} deltas queued in Outbox.',
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Exports a full offline JSON snapshot + clean Markdown files bundle.
  Future<String> exportOfflineBackup() async {
    final db = ref.read(databaseProvider);
    final payload = await LanSyncEngine.exportDeltaMap(db);
    final base = Platform.isWindows
        ? (Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path)
        : Directory.systemTemp.path;
    final backupDir = Directory(p.join(base, 'MxcroDesk', 'backups'));
    await backupDir.create(recursive: true);
    final ts = DateTime.now().millisecondsSinceEpoch;
    final jsonFile = File(p.join(backupDir.path, 'mxcro_backup_$ts.json'));
    await jsonFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
    );

    // Also export clean Markdown .md files for portable Git/Obsidian compatibility
    final notesDir = Directory(p.join(backupDir.path, 'markdown_$ts'));
    await notesDir.create(recursive: true);
    final notes = (payload['notes'] as List?) ?? const [];
    for (final raw in notes) {
      if (raw is! Map) continue;
      final title = ((raw['title'] as String?) ?? 'Untitled').trim();
      final body = (raw['rawText'] as String?) ?? '';
      final safeName = (title.isEmpty ? 'untitled' : title)
          .replaceAll(RegExp(r'[^a-zA-Z0-9_\-\s]'), '')
          .trim()
          .replaceAll(RegExp(r'\s+'), '_');
      final mdFile = File(
        p.join(notesDir.path, '${safeName}_${(raw['id'] as String).substring(0, 6)}.md'),
      );
      await mdFile.writeAsString('# $title\n\n$body\n');
    }

    state = state.copyWith(
      statusMessage: 'Exported JSON + ${notes.length} Markdown notes.',
    );
    return jsonFile.path;
  }

  /// Lossless restore from an exported mxcro_backup_*.json file.
  Future<int> importOfflineBackup(String jsonPath) async {
    if (!ref.read(hasDatabaseProvider)) return 0;
    final file = File(jsonPath.trim());
    if (!file.existsSync()) {
      state = state.copyWith(statusMessage: 'Backup file not found.');
      return 0;
    }
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return 0;
      final merged =
          await LanSyncEngine.mergeDeltaMap(ref.read(databaseProvider), decoded);
      state = state.copyWith(
        statusMessage: 'Restored $merged items from backup.',
        lastSyncAt: DateTime.now(),
      );
      return merged;
    } catch (e) {
      state = state.copyWith(statusMessage: 'Restore failed: $e');
      return 0;
    }
  }
}

final cloudSyncProvider = NotifierProvider<CloudSyncNotifier, CloudSyncState>(
  CloudSyncNotifier.new,
);

class CloudSyncAdapter implements ModuleLifecycleAdapter {
  CloudSyncAdapter(this._ref);

  final Ref _ref;
  bool _loaded = false;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> onLoad() async {
    _loaded = true;
  }

  @override
  Future<void> onUnload() async {
    _loaded = false;
    // Outbox remains persisted in SQLite; zero active network handles.
    if (_ref.mounted) {
      _ref.invalidate(cloudSyncProvider);
    }
  }
}

final cloudSyncAdapterProvider = Provider<CloudSyncAdapter>((ref) {
  return CloudSyncAdapter(ref);
});
