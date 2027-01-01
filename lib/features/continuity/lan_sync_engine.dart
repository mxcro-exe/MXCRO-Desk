// lib/features/continuity/lan_sync_engine.dart
// Stage 6 Zero-Internet Local LAN Wi-Fi Sync (dart:io HttpServer + WebSocket).
// Merges Notes & Tasks via Last-Write-Wins (updatedAt) and closes all sockets
// immediately on module OFF (0 MB RAM / 0% CPU).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/desktop/desktop_bridge.dart';
import '../../core/modules/feature_module.dart';
import '../../core/utils/chime_player.dart';
import '../../data/db/database_provider.dart';
import '../../data/db/mxcro_database.dart';

class LanPeerInfo {
  const LanPeerInfo({
    required this.name,
    required this.ip,
    required this.port,
  });

  final String name;
  final String ip;
  final int port;
}

class LanSyncState {
  const LanSyncState({
    this.isHosting = false,
    this.port = 0,
    this.localIps = const [],
    this.discoveredPeers = const [],
    this.lastStatus = 'Idle',
    this.transferredItems = 0,
  });

  final bool isHosting;
  final int port;
  final List<String> localIps;
  final List<LanPeerInfo> discoveredPeers;
  final String lastStatus;
  final int transferredItems;

  LanSyncState copyWith({
    bool? isHosting,
    int? port,
    List<String>? localIps,
    List<LanPeerInfo>? discoveredPeers,
    String? lastStatus,
    int? transferredItems,
  }) =>
      LanSyncState(
        isHosting: isHosting ?? this.isHosting,
        port: port ?? this.port,
        localIps: localIps ?? this.localIps,
        discoveredPeers: discoveredPeers ?? this.discoveredPeers,
        lastStatus: lastStatus ?? this.lastStatus,
        transferredItems: transferredItems ?? this.transferredItems,
      );
}

class LanSyncEngine extends Notifier<LanSyncState> {
  HttpServer? _server;
  RawDatagramSocket? _udpSocket;
  Timer? _beaconTimer;
  final List<WebSocket> _clients = [];

  @override
  LanSyncState build() {
    ref.onDispose(stopHost);
    return const LanSyncState();
  }

  /// Exports all active Notes + Tasks as a deterministic JSON delta payload.
  static Future<Map<String, dynamic>> exportDeltaMap(MxcroDatabase db) async {
    final notes = await db.select(db.notes).get();
    final tasks = await db.select(db.tasks).get();
    return {
      'version': 1,
      'exportedAtMs': DateTime.now().millisecondsSinceEpoch,
      'notes': [
        for (final n in notes)
          {
            'id': n.id,
            'title': n.title,
            'blocksJson': n.blocksJson,
            'rawText': n.rawText,
            'tagsJson': n.tagsJson,
            'isPinned': n.isPinned,
            'isArchived': n.isArchived,
            'isTrashed': n.isTrashed,
            'updatedAtMs': n.updatedAt.millisecondsSinceEpoch,
          },
      ],
      'tasks': [
        for (final t in tasks)
          {
            'id': t.id,
            'title': t.title,
            'notes': t.notes,
            'tagsJson': t.tagsJson,
            'priority': t.priority,
            'isCompleted': t.isCompleted,
            'dueDate': t.dueDate,
            'rrule': t.rrule,
            'sortOrder': t.sortOrder,
            'updatedAtMs': t.updatedAt.millisecondsSinceEpoch,
          },
      ],
    };
  }

  /// Last-Write-Wins merge of incoming Notes + Tasks JSON delta into Drift SQLite.
  static Future<int> mergeDeltaMap(
    MxcroDatabase db,
    Map<String, dynamic> payload,
  ) async {
    var merged = 0;
    final notesList = (payload['notes'] as List?) ?? const [];
    for (final raw in notesList) {
      if (raw is! Map) continue;
      final id = raw['id'] as String?;
      if (id == null || id.length != 36) continue;
      final remoteTs = (raw['updatedAtMs'] as num?)?.toInt() ?? 0;
      final existing = await db.notesDao.getById(id);
      if (existing != null &&
          existing.updatedAt.millisecondsSinceEpoch >= remoteTs) {
        continue;
      }
      await db.notesDao.upsert(NotesCompanion(
        id: Value(id),
        title: Value((raw['title'] as String?) ?? ''),
        blocksJson: Value((raw['blocksJson'] as String?) ?? '[]'),
        rawText: Value((raw['rawText'] as String?) ?? ''),
        tagsJson: Value((raw['tagsJson'] as String?) ?? '[]'),
        isPinned: Value((raw['isPinned'] as bool?) ?? false),
        isArchived: Value((raw['isArchived'] as bool?) ?? false),
        isTrashed: Value((raw['isTrashed'] as bool?) ?? false),
        updatedAt: Value(DateTime.fromMillisecondsSinceEpoch(remoteTs)),
      ));
      merged++;
    }

    final tasksList = (payload['tasks'] as List?) ?? const [];
    for (final raw in tasksList) {
      if (raw is! Map) continue;
      final id = raw['id'] as String?;
      if (id == null || id.length != 36) continue;
      final remoteTs = (raw['updatedAtMs'] as num?)?.toInt() ?? 0;
      final existing = await (db.select(db.tasks)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (existing != null &&
          existing.updatedAt.millisecondsSinceEpoch >= remoteTs) {
        continue;
      }
      await db.tasksDao.upsert(TasksCompanion(
        id: Value(id),
        title: Value((raw['title'] as String?) ?? 'Untitled'),
        notes: Value((raw['notes'] as String?) ?? ''),
        tagsJson: Value((raw['tagsJson'] as String?) ?? '[]'),
        priority: Value((raw['priority'] as num?)?.toInt() ?? 0),
        isCompleted: Value((raw['isCompleted'] as bool?) ?? false),
        dueDate: Value(raw['dueDate'] as String?),
        rrule: Value(raw['rrule'] as String?),
        sortOrder: Value((raw['sortOrder'] as num?)?.toInt() ?? 0),
        updatedAt: Value(DateTime.fromMillisecondsSinceEpoch(remoteTs)),
      ));
      merged++;
    }

    return merged;
  }

  Future<int> startHost({int preferredPort = 47472}) async {
    if (_server != null) return _server!.port;
    try {
      _server = await HttpServer.bind(
        InternetAddress.anyIPv4,
        preferredPort,
        shared: true,
      );
    } catch (_) {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    }

    final ips = await _discoverLocalIps();
    _server!.listen((req) async {
      if (WebSocketTransformer.isUpgradeRequest(req)) {
        final ws = await WebSocketTransformer.upgrade(req);
        _clients.add(ws);
        ws.listen(
          (msg) async {
            if (msg is! String) return;
            final decoded = jsonDecode(msg);
            if (decoded is! Map<String, dynamic>) return;
            final kind = decoded['type'] as String?;

            if (kind == 'ring') {
              await ref
                  .read(chimePlayerProvider)
                  .previewAlarmTone('radar_alert.wav', loop: false, volume: 1.0);
              ws.add(jsonEncode({'type': 'ring_ack', 'host': Platform.localHostname}));
              if (ref.mounted) {
                state = state.copyWith(lastStatus: 'Ring received from peer!');
              }
              return;
            }

            if (kind == 'clipboard') {
              final text = (decoded['text'] as String?) ?? '';
              if (text.isNotEmpty) {
                await ref.read(desktopBridgeProvider).writeClipboardText(text);
                if (ref.mounted) {
                  state = state.copyWith(
                    lastStatus: 'Received Universal Clipboard (${text.length} chars)',
                    transferredItems: state.transferredItems + 1,
                  );
                }
              }
              ws.add(jsonEncode({'type': 'clipboard_ack'}));
              return;
            }

            if (ref.read(hasDatabaseProvider)) {
              final db = ref.read(databaseProvider);
              final count = await mergeDeltaMap(db, decoded);
              final reply = await exportDeltaMap(db);
              ws.add(jsonEncode(reply));
              if (ref.mounted) {
                state = state.copyWith(
                  lastStatus: 'Synced $count items from peer',
                  transferredItems: state.transferredItems + count,
                );
              }
            }
          },
          onDone: () => _clients.remove(ws),
          onError: (_) => _clients.remove(ws),
        );
      } else {
        req.response
          ..statusCode = HttpStatus.ok
          ..write('MXCRO Desk LAN Sync Endpoint')
          ..close();
      }
    });

    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      unawaited(_startUdpDiscovery(_server!.port));
    }

    state = state.copyWith(
      isHosting: true,
      port: _server!.port,
      localIps: ips,
      lastStatus: 'Listening on port ${_server!.port}',
    );
    return _server!.port;
  }

  Future<void> _startUdpDiscovery(int wsPort) async {
    try {
      _udpSocket?.close();
      final sock = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        47473,
        reuseAddress: true,
      );
      sock.broadcastEnabled = true;
      _udpSocket = sock;

      sock.listen((ev) {
        if (ev != RawSocketEvent.read) return;
        final dg = sock.receive();
        if (dg == null) return;
        try {
          final msg = jsonDecode(utf8.decode(dg.data));
          if (msg is Map && msg['app'] == 'mxcro_desk') {
            final peerPort = (msg['port'] as num?)?.toInt() ?? 47472;
            final peerName = (msg['host'] as String?) ?? 'MXCRO Peer';
            final peerIp = dg.address.address;
            if (state.localIps.contains(peerIp) && peerPort == wsPort) return;
            final existing = state.discoveredPeers
                .where((p) => !(p.ip == peerIp && p.port == peerPort))
                .toList();
            if (ref.mounted) {
              state = state.copyWith(
                discoveredPeers: [
                  LanPeerInfo(name: peerName, ip: peerIp, port: peerPort),
                  ...existing,
                ],
              );
            }
          }
        } catch (_) {}
      });

      final beaconBytes = utf8.encode(jsonEncode({
        'app': 'mxcro_desk',
        'host': Platform.localHostname,
        'port': wsPort,
      }));
      sock.send(beaconBytes, InternetAddress('255.255.255.255'), 47473);
      _beaconTimer?.cancel();
      _beaconTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        _udpSocket?.send(
          beaconBytes,
          InternetAddress('255.255.255.255'),
          47473,
        );
      });
    } catch (_) {}
  }

  Future<void> discoverPeersOnce({Duration timeout = const Duration(seconds: 2)}) async {
    if (_udpSocket != null) return;
    try {
      final sock = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      sock.broadcastEnabled = true;
      final sub = sock.listen((ev) {
        if (ev != RawSocketEvent.read) return;
        final dg = sock.receive();
        if (dg == null) return;
        try {
          final msg = jsonDecode(utf8.decode(dg.data));
          if (msg is Map && msg['app'] == 'mxcro_desk') {
            final peer = LanPeerInfo(
              name: (msg['host'] as String?) ?? 'MXCRO Peer',
              ip: dg.address.address,
              port: (msg['port'] as num?)?.toInt() ?? 47472,
            );
            final deduped = state.discoveredPeers
                .where((p) => !(p.ip == peer.ip && p.port == peer.port))
                .toList();
            if (ref.mounted) {
              state = state.copyWith(discoveredPeers: [peer, ...deduped]);
            }
          }
        } catch (_) {}
      });
      await Future<void>.delayed(timeout);
      await sub.cancel();
      sock.close();
    } catch (_) {}
  }

  Future<bool> ringPeer(String host, int port) async {
    try {
      final ws = await WebSocket.connect('ws://$host:$port')
          .timeout(const Duration(seconds: 4));
      ws.add(jsonEncode({'type': 'ring', 'from': Platform.localHostname}));
      await ws.close();
      state = state.copyWith(lastStatus: 'Rang peer at $host:$port');
      return true;
    } catch (_) {
      state = state.copyWith(lastStatus: 'Unable to reach peer at $host:$port');
      return false;
    }
  }

  Future<bool> pushClipboardToPeer(String host, int port, String text) async {
    if (text.trim().isEmpty) return false;
    try {
      final ws = await WebSocket.connect('ws://$host:$port')
          .timeout(const Duration(seconds: 4));
      ws.add(jsonEncode({'type': 'clipboard', 'text': text}));
      await ws.close();
      state = state.copyWith(
        lastStatus: 'Pushed clipboard to $host:$port',
        transferredItems: state.transferredItems + 1,
      );
      return true;
    } catch (_) {
      state = state.copyWith(lastStatus: 'Clipboard push failed ($host:$port)');
      return false;
    }
  }

  Future<int> syncWithPeer(String host, int port) async {
    if (!ref.read(hasDatabaseProvider)) return 0;
    final db = ref.read(databaseProvider);
    final ws = await WebSocket.connect('ws://$host:$port');
    final completer = Completer<int>();
    final localPayload = await exportDeltaMap(db);
    ws.add(jsonEncode(localPayload));

    ws.listen(
      (msg) async {
        if (msg is String && !completer.isCompleted) {
          final incoming = jsonDecode(msg) as Map<String, dynamic>;
          final merged = await mergeDeltaMap(db, incoming);
          state = state.copyWith(
            lastStatus: 'Peer sync complete ($merged updated)',
            transferredItems: state.transferredItems + merged,
          );
          completer.complete(merged);
          await ws.close();
        }
      },
      onError: (Object e) {
        if (!completer.isCompleted) completer.completeError(e);
      },
      onDone: () {
        if (!completer.isCompleted) completer.complete(0);
      },
    );

    return completer.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () {
        ws.close();
        return 0;
      },
    );
  }

  Future<void> stopHost() async {
    _beaconTimer?.cancel();
    _beaconTimer = null;
    _udpSocket?.close();
    _udpSocket = null;
    for (final c in List<WebSocket>.from(_clients)) {
      try {
        await c.close();
      } catch (_) {}
    }
    _clients.clear();
    try {
      await _server?.close(force: true);
    } catch (e) {
      debugPrint('LAN server close: $e');
    }
    _server = null;
    if (ref.mounted) {
      state = state.copyWith(isHosting: false, port: 0, lastStatus: 'Stopped');
    }
  }

  Future<List<String>> _discoverLocalIps() async {
    try {
      final ifaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );
      return [
        for (final i in ifaces)
          for (final addr in i.addresses)
            if (!addr.isLoopback) addr.address,
      ];
    } catch (_) {
      return const ['127.0.0.1'];
    }
  }
}

final lanSyncProvider = NotifierProvider<LanSyncEngine, LanSyncState>(
  LanSyncEngine.new,
);

class LanSyncAdapter implements ModuleLifecycleAdapter {
  LanSyncAdapter(this._ref) : _engine = _ref.read(lanSyncProvider.notifier);

  final Ref _ref;
  final LanSyncEngine _engine;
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
    if (_ref.mounted) {
      await _engine.stopHost();
    }
  }
}

final lanSyncAdapterProvider = Provider<LanSyncAdapter>((ref) {
  return LanSyncAdapter(ref);
});
