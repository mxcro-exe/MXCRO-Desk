// lib/features/continuity/continuity_screen.dart
// Stage 6 Continuity Hub: Local LAN Wi-Fi Sync, Supabase Free-Tier Sync, & Offline Backups.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/desktop/desktop_bridge.dart';
import '../../core/modules/feature_module.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../data/db/database_provider.dart';
import 'cloud_sync_engine.dart';
import 'lan_sync_engine.dart';

class ContinuityScreen extends ConsumerStatefulWidget {
  const ContinuityScreen({super.key});

  @override
  ConsumerState<ContinuityScreen> createState() => _ContinuityScreenState();
}

class _ContinuityScreenState extends ConsumerState<ContinuityScreen> {
  final _peerIpCtrl = TextEditingController(text: '192.168.1.10');
  final _peerPortCtrl = TextEditingController(text: '47472');
  final _supaUrlCtrl = TextEditingController();
  final _supaKeyCtrl = TextEditingController();
  final _supaEmailCtrl = TextEditingController();
  final _supaPassCtrl = TextEditingController();
  String _backupPath = '';

  @override
  void dispose() {
    _peerIpCtrl.dispose();
    _peerPortCtrl.dispose();
    _supaUrlCtrl.dispose();
    _supaKeyCtrl.dispose();
    _supaEmailCtrl.dispose();
    _supaPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final modules = ref.watch(moduleRegistryProvider);
    final lanEnabled = modules.isEnabled(FeatureModuleId.lanSync);
    final cloudEnabled = modules.isEnabled(FeatureModuleId.cloudSync);
    final lanState = ref.watch(lanSyncProvider);
    final cloudState = ref.watch(cloudSyncProvider);
    final hasDb = ref.watch(hasDatabaseProvider);

    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons300.chevronLeft, color: tokens.accent),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Continuity · LAN & Cloud Sync',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Local LAN Wi-Fi Sync ─────────────────────────────────
                if (lanEnabled)
                  MxcroDoubleBezelCard(
                    iridescentBorder: lanState.isHosting,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons300.wifi,
                                size: 18, color: tokens.accent),
                            const SizedBox(width: 8),
                            Text('Local LAN Wi-Fi Sync (Zero Internet)',
                                style: Theme.of(context).textTheme.titleLarge),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          lanState.isHosting
                              ? 'Hosting on ${lanState.localIps.join(', ')} : ${lanState.port}'
                              : lanState.lastStatus,
                          style: MxcroTypography.mono(
                            color: lanState.isHosting
                                ? MxcroColors.success
                                : tokens.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            MxcroPillButton(
                              label: lanState.isHosting
                                  ? 'Stop LAN Host'
                                  : 'Start LAN Host',
                              leadingIcon: lanState.isHosting
                                  ? LucideIcons300.square
                                  : LucideIcons300.radio,
                              onPressed: () => lanState.isHosting
                                  ? ref.read(lanSyncProvider.notifier).stopHost()
                                  : ref
                                      .read(lanSyncProvider.notifier)
                                      .startHost(),
                            ),
                            MxcroPillButton(
                              label: 'Scan Peers (UDP)',
                              compact: true,
                              primary: false,
                              leadingIcon: LucideIcons300.radar,
                              onPressed: () => ref
                                  .read(lanSyncProvider.notifier)
                                  .discoverPeersOnce(),
                            ),
                          ],
                        ),
                        if (lanState.discoveredPeers.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final p in lanState.discoveredPeers)
                                ActionChip(
                                  avatar: const Icon(LucideIcons300.laptop, size: 14),
                                  label: Text('${p.name} (${p.ip}:${p.port})'),
                                  onPressed: () {
                                    _peerIpCtrl.text = p.ip;
                                    _peerPortCtrl.text = '${p.port}';
                                    ref
                                        .read(lanSyncProvider.notifier)
                                        .syncWithPeer(p.ip, p.port);
                                  },
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: _peerIpCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Peer IP (PC or Phone)',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _peerPortCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Port',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            MxcroPillButton(
                              label: 'Sync Peer',
                              compact: true,
                              primary: false,
                              onPressed: () => ref
                                  .read(lanSyncProvider.notifier)
                                  .syncWithPeer(
                                    _peerIpCtrl.text.trim(),
                                    int.tryParse(_peerPortCtrl.text.trim()) ??
                                        47472,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            MxcroPillButton(
                              label: 'Ring Peer',
                              compact: true,
                              primary: false,
                              leadingIcon: LucideIcons300.bellRing,
                              onPressed: () => ref
                                  .read(lanSyncProvider.notifier)
                                  .ringPeer(
                                    _peerIpCtrl.text.trim(),
                                    int.tryParse(_peerPortCtrl.text.trim()) ??
                                        47472,
                                  ),
                            ),
                            MxcroPillButton(
                              label: 'Push Clipboard',
                              compact: true,
                              primary: false,
                              leadingIcon: LucideIcons300.clipboardPaste,
                              onPressed: () async {
                                final clip = await ref
                                    .read(desktopBridgeProvider)
                                    .readClipboardText();
                                if (clip.trim().isEmpty) return;
                                await ref
                                    .read(lanSyncProvider.notifier)
                                    .pushClipboardToPeer(
                                      _peerIpCtrl.text.trim(),
                                      int.tryParse(_peerPortCtrl.text.trim()) ??
                                          47472,
                                      clip,
                                    );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                else
                  const MxcroDoubleBezelCard(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Local LAN Sync is OFF in Feature Modules (0 MB RAM / 0 sockets open).',
                    ),
                  ),

                const SizedBox(height: 16),

                // ── Supabase Free-Tier Cloud Sync ────────────────────────
                if (cloudEnabled)
                  MxcroDoubleBezelCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons300.cloud,
                                size: 18, color: tokens.accent),
                            const SizedBox(width: 8),
                            Text('Supabase Free-Tier Delta Sync',
                                style: Theme.of(context).textTheme.titleLarge),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cloudState.statusMessage,
                          style: MxcroTypography.mono(
                            color: cloudState.isProjectPaused
                                ? MxcroColors.warning
                                : tokens.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _supaUrlCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Supabase Project URL',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _supaKeyCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Supabase Anon Key',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _supaEmailCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Email (Optional Auth)',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _supaPassCtrl,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Password',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            MxcroPillButton(
                              label: 'Save & Push Outbox',
                              compact: true,
                              leadingIcon: LucideIcons300.cloudUpload,
                              onPressed: () async {
                                final ctrl =
                                    ref.read(cloudSyncProvider.notifier);
                                ctrl.configure(
                                  projectUrl: _supaUrlCtrl.text,
                                  anonKey: _supaKeyCtrl.text,
                                );
                                if (_supaEmailCtrl.text.trim().isNotEmpty) {
                                  await ctrl.signInWithPassword(
                                    email: _supaEmailCtrl.text,
                                    password: _supaPassCtrl.text,
                                  );
                                }
                                await ctrl.pushOutbox();
                              },
                            ),
                            MxcroPillButton(
                              label: 'Pull Deltas',
                              compact: true,
                              primary: false,
                              leadingIcon: LucideIcons300.cloudDownload,
                              onPressed: () async {
                                final ctrl =
                                    ref.read(cloudSyncProvider.notifier);
                                ctrl.configure(
                                  projectUrl: _supaUrlCtrl.text,
                                  anonKey: _supaKeyCtrl.text,
                                );
                                await ctrl.pullDeltas();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                else
                  const MxcroDoubleBezelCard(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Supabase Cloud Sync is OFF in Feature Modules (0 MB RAM).',
                    ),
                  ),

                const SizedBox(height: 16),

                // ── Offline Backup ───────────────────────────────────────
                MxcroDoubleBezelCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Offline Vault Backup (.json + Markdown)',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 6),
                      Text(
                        'Exports all SQLite Notes & Tasks as .json + clean .md files, or restores cleanly from a .json snapshot.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          MxcroPillButton(
                            label: 'Export Backup Now',
                            compact: true,
                            leadingIcon: LucideIcons300.download,
                            onPressed: hasDb
                                ? () async {
                                    final path = await ref
                                        .read(cloudSyncProvider.notifier)
                                        .exportOfflineBackup();
                                    if (mounted) {
                                      setState(() => _backupPath = path);
                                    }
                                  }
                                : null,
                          ),
                          if (_backupPath.isNotEmpty)
                            MxcroPillButton(
                              label: 'Restore Latest',
                              compact: true,
                              primary: false,
                              leadingIcon: LucideIcons300.upload,
                              onPressed: hasDb
                                  ? () async {
                                      final count = await ref
                                          .read(cloudSyncProvider.notifier)
                                          .importOfflineBackup(_backupPath);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Restored $count items from backup.',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  : null,
                            ),
                        ],
                      ),
                      if (_backupPath.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        SelectableText(
                          'Saved: $_backupPath',
                          style: MxcroTypography.mono(
                            color: MxcroColors.success,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
