// lib/features/vibe_coder/vibe_coder_screen.dart
// Stage 5 Vibe-Coder Pro Workspace:
//   1. AI Prompt Vault ({{vars}} filler)
//   2. Offline Dev Tools (JSON Formatter/Minifier, JWT Decoder, Regex Tester)
//   3. Encrypted .env Secrets Vault
//   4. Text Expander Snippets
//   5. Pomodoro Focus + Windows Caffeine Toggle

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/desktop/desktop_bridge.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../data/db/database_provider.dart';
import '../../data/db/mxcro_database.dart';
import '../vault/vault_lock.dart';
import 'pomodoro_notifier.dart';
import 'vibe_coder_tools.dart';

const _uuid = Uuid();

class VibeCoderScreen extends ConsumerStatefulWidget {
  const VibeCoderScreen({super.key});

  @override
  ConsumerState<VibeCoderScreen> createState() => _VibeCoderScreenState();
}

class _VibeCoderScreenState extends ConsumerState<VibeCoderScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final hasDb = ref.watch(hasDatabaseProvider);
    final isPanic = ref.watch(vaultLockProvider).isPanicDecoyMode;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Vibe-Coder Pro Studio',
                  style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 4),
              Text(
                'Zero-Cloud Offline Dev Tools · Prompt Vault · Encrypted .env Secrets',
                style: MxcroTypography.mono(
                  color: tokens.textMuted,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 16),

              // Tool Tabs
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _TabPill(
                    label: 'Prompt Vault',
                    icon: LucideIcons300.sparkles,
                    selected: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                  _TabPill(
                    label: 'JSON / JWT / Regex',
                    icon: LucideIcons300.braces,
                    selected: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                  _TabPill(
                    label: '.env Vault',
                    icon: LucideIcons300.keyRound,
                    selected: _tabIndex == 2,
                    onTap: () => setState(() => _tabIndex = 2),
                  ),
                  _TabPill(
                    label: 'Focus & Caffeine',
                    icon: LucideIcons300.timer,
                    selected: _tabIndex == 3,
                    onTap: () => setState(() => _tabIndex = 3),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              if (_tabIndex == 0) _PromptVaultPanel(hasDb: hasDb),
              if (_tabIndex == 1) const _DevToolsPanel(),
              if (_tabIndex == 2)
                isPanic
                    ? const MxcroDoubleBezelCard(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'No .env secrets stored in this workspace.',
                        ),
                      )
                    : _EnvVaultPanel(hasDb: hasDb),
              if (_tabIndex == 3) const _PomodoroPanel(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: ShapeDecoration(
          color: selected ? tokens.accentMuted : tokens.bezelOuter,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? tokens.accent : tokens.outerBorder,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14, color: selected ? tokens.accent : tokens.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? tokens.accent : tokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromptVaultPanel extends ConsumerStatefulWidget {
  const _PromptVaultPanel({required this.hasDb});

  final bool hasDb;

  @override
  ConsumerState<_PromptVaultPanel> createState() => _PromptVaultPanelState();
}

class _PromptVaultPanelState extends ConsumerState<_PromptVaultPanel> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController(
    text: 'Refactor {{module}} in {{language}} to minimize {{metric}}.',
  );
  final Map<String, String> _varValues = {};
  String _copiedPreview = '';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePrompt() async {
    if (!widget.hasDb || _bodyCtrl.text.trim().isEmpty) return;
    await ref.read(databaseProvider).vibeCoderDao.upsertPrompt(
          PromptTemplatesCompanion.insert(
            id: _uuid.v4(),
            title: _titleCtrl.text.trim().isEmpty
                ? 'Prompt ${_uuid.v4().substring(0, 4)}'
                : _titleCtrl.text.trim(),
            templateBody: _bodyCtrl.text,
          ),
        );
    _titleCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final vars = VibeCoderTools.extractPromptVars(_bodyCtrl.text);
    final compiled = VibeCoderTools.compilePrompt(_bodyCtrl.text, _varValues);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MxcroDoubleBezelCard(
          iridescentBorder: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleCtrl,
                style: TextStyle(color: tokens.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Prompt name (e.g. Perf Audit)',
                  hintStyle: TextStyle(color: tokens.textMuted),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _bodyCtrl,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                style: MxcroTypography.mono(color: tokens.textPrimary, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Use {{variable}} placeholders…',
                  hintStyle: TextStyle(color: tokens.textMuted),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: tokens.innerBorder),
                  ),
                ),
              ),
              if (vars.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final v in vars)
                      SizedBox(
                        width: 170,
                        child: TextField(
                          onChanged: (val) =>
                              setState(() => _varValues[v] = val),
                          style: TextStyle(
                            color: tokens.textPrimary,
                            fontSize: 12.5,
                          ),
                          decoration: InputDecoration(
                            labelText: '{{$v}}',
                            labelStyle: MxcroTypography.mono(
                              color: tokens.accent,
                              fontSize: 11,
                            ),
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Text(
                compiled,
                style: MxcroTypography.mono(
                  color: tokens.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  MxcroPillButton(
                    label: 'Copy Prompt',
                    compact: true,
                    leadingIcon: LucideIcons300.copy,
                    onPressed: () async {
                      await ref
                          .read(desktopBridgeProvider)
                          .writeClipboardText(compiled);
                      if (mounted) {
                        setState(() => _copiedPreview = 'Copied to clipboard!');
                      }
                    },
                  ),
                  if (widget.hasDb)
                    MxcroPillButton(
                      label: 'Save Template',
                      compact: true,
                      primary: false,
                      leadingIcon: LucideIcons300.save,
                      onPressed: _savePrompt,
                    ),
                ],
              ),
              if (_copiedPreview.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _copiedPreview,
                    style: MxcroTypography.mono(
                      color: MxcroColors.success,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (widget.hasDb) ...[
          const SizedBox(height: 14),
          StreamBuilder<List<PromptTemplate>>(
            stream: ref.read(databaseProvider).vibeCoderDao.watchPrompts(),
            builder: (context, snap) {
              final list = snap.data ?? const [];
              if (list.isEmpty) return const SizedBox.shrink();
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in list)
                    ActionChip(
                      label: Text(p.title),
                      onPressed: () {
                        setState(() => _bodyCtrl.text = p.templateBody);
                      },
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

class _DevToolsPanel extends StatefulWidget {
  const _DevToolsPanel();

  @override
  State<_DevToolsPanel> createState() => _DevToolsPanelState();
}

class _DevToolsPanelState extends State<_DevToolsPanel> {
  final _inputCtrl = TextEditingController(
    text: '{"app":"MXCRO Desk","offline":true}',
  );
  final _regexCtrl = TextEditingController(text: r'\b[A-Z]{3,}\b');
  String _output = '';
  String _error = '';

  @override
  void dispose() {
    _inputCtrl.dispose();
    _regexCtrl.dispose();
    super.dispose();
  }

  void _run(String Function() fn) {
    try {
      final res = fn();
      setState(() {
        _output = res;
        _error = '';
      });
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return MxcroDoubleBezelCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _inputCtrl,
            maxLines: 4,
            style: MxcroTypography.mono(color: tokens.textPrimary, fontSize: 12.5),
            decoration: InputDecoration(
              labelText: 'Input (JSON / JWT / Text)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _regexCtrl,
            style: MxcroTypography.mono(color: tokens.accent, fontSize: 12.5),
            decoration: InputDecoration(
              labelText: 'Regex Pattern',
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MxcroPillButton(
                label: 'Format JSON',
                compact: true,
                onPressed: () =>
                    _run(() => VibeCoderTools.formatJson(_inputCtrl.text)),
              ),
              MxcroPillButton(
                label: 'Minify JSON',
                compact: true,
                primary: false,
                onPressed: () =>
                    _run(() => VibeCoderTools.minifyJson(_inputCtrl.text)),
              ),
              MxcroPillButton(
                label: 'Decode JWT',
                compact: true,
                primary: false,
                onPressed: () => _run(() {
                  final jwt = VibeCoderTools.decodeJwt(_inputCtrl.text);
                  return 'HEADER:\n${jwt.headerJson}\n\nPAYLOAD:\n${jwt.payloadJson}\nEXPIRED: ${jwt.isExpired}';
                }),
              ),
              MxcroPillButton(
                label: 'Test Regex',
                compact: true,
                primary: false,
                onPressed: () => _run(() {
                  final matches = VibeCoderTools.runRegex(
                    _regexCtrl.text,
                    _inputCtrl.text,
                  );
                  return 'Matches (${matches.length}): ${matches.map((m) => m.value).join(', ')}';
                }),
              ),
            ],
          ),
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(_error, style: const TextStyle(color: MxcroColors.danger)),
          ],
          if (_output.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: ShapeDecoration(
                color: tokens.bezelOuter,
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: SelectableText(
                _output,
                style: MxcroTypography.mono(
                  color: tokens.textPrimary,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EnvVaultPanel extends ConsumerStatefulWidget {
  const _EnvVaultPanel({required this.hasDb});

  final bool hasDb;

  @override
  ConsumerState<_EnvVaultPanel> createState() => _EnvVaultPanelState();
}

class _EnvVaultPanelState extends ConsumerState<_EnvVaultPanel> {
  final _envCtrl = TextEditingController(text: 'prod');
  final _keyCtrl = TextEditingController();
  final _valCtrl = TextEditingController();
  final _passCtrl = TextEditingController(text: 'mxcro-vault');

  @override
  void dispose() {
    _envCtrl.dispose();
    _keyCtrl.dispose();
    _valCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSecret() async {
    if (!widget.hasDb ||
        _keyCtrl.text.trim().isEmpty ||
        _valCtrl.text.trim().isEmpty) {
      return;
    }
    final cipher = VibeCoderTools.encryptSecret(
      _valCtrl.text.trim(),
      _passCtrl.text,
    );
    await ref.read(databaseProvider).vibeCoderDao.upsertSecret(
          VaultSecretsCompanion.insert(
            id: _uuid.v4(),
            envName: Value(_envCtrl.text.trim().isEmpty ? 'prod' : _envCtrl.text.trim())
                .value,
            keyName: _keyCtrl.text.trim(),
            cipherValue: cipher,
          ),
        );
    _keyCtrl.clear();
    _valCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return MxcroDoubleBezelCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 110,
                child: TextField(
                  controller: _envCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Env',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 180,
                child: TextField(
                  controller: _keyCtrl,
                  decoration: const InputDecoration(
                    labelText: 'KEY_NAME',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 220,
                child: TextField(
                  controller: _valCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Secret Value',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 170,
                child: TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Vault Passphrase',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              MxcroPillButton(
                label: 'Encrypt & Save',
                compact: true,
                leadingIcon: LucideIcons300.lock,
                onPressed: _saveSecret,
              ),
            ],
          ),
          if (widget.hasDb) ...[
            const SizedBox(height: 14),
            StreamBuilder<List<VaultSecret>>(
              stream: ref.read(databaseProvider).vibeCoderDao.watchSecrets(),
              builder: (context, snap) {
                final list = snap.data ?? const [];
                if (list.isEmpty) {
                  return Text(
                    'No encrypted .env entries saved yet.',
                    style: TextStyle(color: tokens.textMuted),
                  );
                }
                return Column(
                  children: [
                    for (final s in list)
                      ListTile(
                        dense: true,
                        leading: Icon(LucideIcons300.keyRound,
                            size: 16, color: tokens.accent),
                        title: Text('[${s.envName}] ${s.keyName}',
                            style: MxcroTypography.mono(
                                color: tokens.textPrimary, fontSize: 12.5)),
                        subtitle: Text('Encrypted (${s.cipherValue.substring(0, 12)}…)',
                            style: MxcroTypography.mono(
                                color: tokens.textMuted, fontSize: 11)),
                        trailing: IconButton(
                          icon: Icon(LucideIcons300.copy,
                              size: 16, color: tokens.accent),
                          onPressed: () async {
                            try {
                              final plain = VibeCoderTools.decryptSecret(
                                s.cipherValue,
                                _passCtrl.text,
                              );
                              await ref
                                  .read(desktopBridgeProvider)
                                  .writeClipboardText(plain);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Decrypted & copied ${s.keyName}'),
                                  ),
                                );
                              }
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Wrong Vault Passphrase — decryption rejected',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _PomodoroPanel extends ConsumerWidget {
  const _PomodoroPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final pomo = ref.watch(pomodoroProvider);
    final ctrl = ref.read(pomodoroProvider.notifier);

    return MxcroDoubleBezelCard(
      iridescentBorder: pomo.isRunning,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            pomo.isBreak ? 'RECOVERY BREAK' : 'DEEP FOCUS SESSION',
            style: MxcroTypography.mono(
              color: tokens.accent,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            pomo.formattedClock,
            style: MxcroTypography.mono(
              color: tokens.textPrimary,
              fontSize: 48,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: pomo.progress,
            minHeight: 6,
            borderRadius: BorderRadius.circular(999),
            backgroundColor: tokens.innerBorder,
            valueColor: AlwaysStoppedAnimation<Color>(tokens.accent),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              MxcroPillButton(
                label: pomo.isRunning ? 'Pause' : 'Start Focus',
                leadingIcon: pomo.isRunning
                    ? LucideIcons300.pause
                    : LucideIcons300.play,
                onPressed: pomo.isRunning ? ctrl.pause : ctrl.start,
              ),
              MxcroPillButton(
                label: 'Reset 25m',
                primary: false,
                onPressed: () => ctrl.reset(minutes: 25),
              ),
              MxcroPillButton(
                label: pomo.caffeineEnabled ? 'Caffeine: ON' : 'Caffeine: OFF',
                primary: false,
                leadingIcon: LucideIcons300.coffee,
                onPressed: ctrl.toggleCaffeine,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
