import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/alarm/alarm_engine.dart';
import '../../core/desktop/desktop_bridge.dart';
import '../../core/hotkeys/hotkey_registry.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/modules/feature_module.dart';
import '../../core/motion/mxcro_motion.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../core/utils/chime_player.dart';
import '../../data/db/database_provider.dart';
import '../alarms/alarm_ringing_dialog.dart';
import '../alarms/alarms_notifier.dart';
import '../capture/screen_capture_screen.dart';
import '../clipboard/clipboard_screen.dart';
import '../continuity/cloud_sync_engine.dart';
import '../continuity/continuity_screen.dart';
import '../continuity/lan_sync_engine.dart';
import '../desktop_widgets/desktop_widgets_screen.dart';
import '../notes/notes_screen.dart';
import '../settings/feature_modules_screen.dart';
import '../tasks/tasks_screen.dart';
import '../vault/vault_lock.dart';
import '../vibe_coder/pomodoro_notifier.dart';
import '../vibe_coder/vibe_coder_screen.dart';
import '../voice_memos/voice_memos_screen.dart';

enum WorkspaceSection { workspace, notes, tasks, vibeCoder, modules }

class _DemoTaskItem {
  const _DemoTaskItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.done,
  });

  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final bool done;

  _DemoTaskItem copyWith({bool? done}) => _DemoTaskItem(
        id: id,
        title: title,
        subtitle: subtitle,
        tag: tag,
        done: done ?? this.done,
      );
}

class _DemoChecklistController extends Notifier<List<_DemoTaskItem>> {
  @override
  List<_DemoTaskItem> build() => const [
        _DemoTaskItem(
          id: 't1',
          title: 'Check XAU/USD NY Open Liquidity Sweep',
          subtitle: 'Pinned Desktop Widget · 12:00 PM Alert',
          tag: '!high',
          done: false,
        ),
        _DemoTaskItem(
          id: 't2',
          title: 'நாளை காலை 9 மணிக்கு மின்சார கட்டணம் செலுத்தவும்',
          subtitle: 'தமிழ் + English Smart Reminder · Alarm Ready',
          tag: '#home',
          done: false,
        ),
        _DemoTaskItem(
          id: 't3',
          title: 'Review Drift SQLite FTS5 Schema Migration',
          subtitle: 'Stage 2 Architecture Check',
          tag: '#dev',
          done: true,
        ),
      ];

  void toggle(String id, bool value) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(done: value) else item,
    ];
  }
}

final _demoChecklistProvider =
    NotifierProvider<_DemoChecklistController, List<_DemoTaskItem>>(
  _DemoChecklistController.new,
);

/// Root adaptive navigation shell with Dynamic Island Live Activity pill,
/// module-gated entry points, and Apple-style Bento showcase.
class MxcroWorkspaceShell extends ConsumerStatefulWidget {
  const MxcroWorkspaceShell({super.key});

  @override
  ConsumerState<MxcroWorkspaceShell> createState() =>
      _MxcroWorkspaceShellState();
}

class _MxcroWorkspaceShellState extends ConsumerState<MxcroWorkspaceShell> {
  WorkspaceSection _current = WorkspaceSection.workspace;
  int _islandCycleIndex = 0;
  StreamSubscription<AlarmEvent>? _alarmSub;
  StreamSubscription<DesktopCallbackEvent>? _desktopSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _bootstrapRuntimeAdapters();
      if (ref.read(hasDatabaseProvider)) {
        final engine = ref.read(alarmEngineProvider);
        _alarmSub = engine.onAlarmFired.listen(_onAlarmFired);
      }
      _desktopSub =
          ref.read(desktopBridgeProvider).events.listen(_onDesktopEvent);
    });
  }

  Future<void> _bootstrapRuntimeAdapters() async {
    if (!mounted) return;
    final reg = ref.read(moduleRegistryProvider.notifier);
    final dwAdapter = ref.read(desktopWidgetsAdapterProvider);
    final clipAdapter = ref.read(clipboardAdapterProvider);
    final pomoAdapter = ref.read(pomodoroModuleAdapterProvider);
    final lanAdapter = ref.read(lanSyncAdapterProvider);
    final cloudAdapter = ref.read(cloudSyncAdapterProvider);
    final voiceAdapter = ref.read(voiceMemosAdapterProvider);
    final hotkeys = ref.read(hotkeyRegistryProvider.notifier);

    await reg.registerAdapter(FeatureModuleId.desktopWidgets, dwAdapter);
    if (!mounted) return;
    await reg.registerAdapter(FeatureModuleId.clipboardHistory, clipAdapter);
    if (!mounted) return;
    await reg.registerAdapter(FeatureModuleId.pomodoroFocus, pomoAdapter);
    if (!mounted) return;
    await reg.registerAdapter(FeatureModuleId.lanSync, lanAdapter);
    if (!mounted) return;
    await reg.registerAdapter(FeatureModuleId.cloudSync, cloudAdapter);
    if (!mounted) return;
    await reg.registerAdapter(FeatureModuleId.voiceMemos, voiceAdapter);
    if (!mounted) return;
    await hotkeys.syncWithModules(ref.read(moduleRegistryProvider));
  }

  void _onDesktopEvent(DesktopCallbackEvent ev) {
    if (!mounted) return;
    if (ev.method == 'trayAction') {
      final action = ev.args['action'] as String?;
      if (action == 'quick_note') {
        _openSpotlight(SpotlightMode.quickNote);
      } else if (action == 'quick_reminder') {
        _openSpotlight(SpotlightMode.quickReminder);
      } else if (action == 'screen_snip') {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ScreenCaptureScreen()),
        );
      }
      return;
    }

    if (ev.method == 'hotkeyTriggered') {
      final id = (ev.args['id'] as num?)?.toInt();
      final bridge = ref.read(desktopBridgeProvider);
      if (id == HotkeyActionId.quickNote.nativeId) {
        bridge.restoreFromTray();
        _openSpotlight(SpotlightMode.quickNote);
      } else if (id == HotkeyActionId.quickReminder.nativeId) {
        bridge.restoreFromTray();
        _openSpotlight(SpotlightMode.quickReminder);
      } else if (id == HotkeyActionId.stickyScratchpad.nativeId) {
        bridge.restoreFromTray();
        _openScratchpad();
      } else if (id == HotkeyActionId.commandPalette.nativeId) {
        bridge.restoreFromTray();
        _openSpotlight(SpotlightMode.search);
      } else if (id == HotkeyActionId.screenSnip.nativeId) {
        bridge.restoreFromTray();
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ScreenCaptureScreen()),
        );
      } else if (id == HotkeyActionId.clipboardHistory.nativeId) {
        bridge.restoreFromTray();
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ClipboardScreen()),
        );
      } else if (id == HotkeyActionId.eyedropper.nativeId) {
        bridge.samplePixelHex().then((hex) {
          bridge.writeClipboardText(hex);
        });
      } else if (id == HotkeyActionId.pinWindowTop.nativeId) {
        bridge.toggleActiveWindowTopmost();
      } else if (id == HotkeyActionId.aiPromptVault.nativeId) {
        if (ref
            .read(moduleRegistryProvider)
            .isEnabled(FeatureModuleId.vibeCoderTools)) {
          bridge.restoreFromTray();
          setState(() => _current = WorkspaceSection.vibeCoder);
        }
      }
    }
  }

  void _openSpotlight(SpotlightMode mode) {
    showDialog<void>(
      context: context,
      builder: (_) => SpotlightPaletteDialog(initialMode: mode),
    );
  }

  void _openScratchpad() {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mini Sticky Scratchpad'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Jot down quick scratchpad notes…',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          MxcroPillButton(
            label: 'Pin Widget',
            compact: true,
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DesktopWidgetsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    ).then((_) => ctrl.dispose());
  }

  void _onAlarmFired(AlarmEvent event) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlarmRingingDialog(event: event),
    );
  }

  @override
  void dispose() {
    _alarmSub?.cancel();
    _desktopSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ModuleRegistryState>(moduleRegistryProvider, (_, next) {
      ref.read(hotkeyRegistryProvider.notifier).syncWithModules(next);
    });
    final tokens = context.tokens;
    final strings = ref.watch(appStringsProvider);
    final modules = ref.watch(moduleRegistryProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= MxcroMetrics.mobileBreakpoint;

    // Zero-load UI gate: hide Vibe-Coder entry point when toggled OFF!
    final vibeEnabled = modules.isEnabled(FeatureModuleId.vibeCoderTools);
    if (!vibeEnabled && _current == WorkspaceSection.vibeCoder) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _current = WorkspaceSection.workspace);
        }
      });
    }

    final navItems = <(WorkspaceSection, String, IconData)>[
      (
        WorkspaceSection.workspace,
        strings.navWorkspace,
        LucideIcons300.layoutGrid,
      ),
      (WorkspaceSection.notes, strings.navNotes, LucideIcons300.notebook),
      (WorkspaceSection.tasks, strings.navTasks, LucideIcons300.squareCheck),
      if (vibeEnabled)
        (
          WorkspaceSection.vibeCoder,
          strings.navVibeCoder,
          LucideIcons300.terminal,
        ),
      (
        WorkspaceSection.modules,
        strings.navModules,
        LucideIcons300.slidersHorizontal,
      ),
    ];

    final activity = _buildIslandActivity(strings, modules);

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: SafeArea(
        child: Stack(
          children: [
            Row(
              children: [
                if (isDesktop)
                  _DesktopSidebar(
                    items: navItems,
                    current: _current,
                    strings: strings,
                    onSelect: (s) => setState(() => _current = s),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      // Space for Top-Center Dynamic Island Live Activity Pill
                      const SizedBox(height: 62),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          switchInCurve: MxcroSprings.appleEase,
                          child: KeyedSubtree(
                            key: ValueKey(_current),
                            child: _buildBody(context, strings, modules),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Top-Center Dynamic Island Pill
            Positioned(
              top: 10,
              left: isDesktop ? 236 : 0,
              right: 0,
              child: Center(
                child: MxcroDynamicIsland(
                  activity: activity,
                  onTap: () => setState(() {
                    _islandCycleIndex = (_islandCycleIndex + 1) % 4;
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: isDesktop
          ? null
          : _MobileBottomBar(
              items: navItems,
              current: _current,
              onSelect: (s) => setState(() => _current = s),
            ),
    );
  }

  DynamicIslandActivity _buildIslandActivity(
    AppStrings strings,
    ModuleRegistryState modules,
  ) {
    final pomodoroOn = modules.isEnabled(FeatureModuleId.pomodoroFocus);
    final lanOn = modules.isEnabled(FeatureModuleId.lanSync);
    final hasDb = ref.watch(hasDatabaseProvider);
    final nextAlarm = hasDb ? ref.watch(nextPendingAlarmProvider) : null;
    final alarmMetric = nextAlarm != null
        ? _formatAlarmMetric(
            DateTime.fromMillisecondsSinceEpoch(nextAlarm.fireAtMs),
          )
        : '12:00 PM';
    final alarmTitle = nextAlarm != null ? nextAlarm.title : strings.islandAlarm;

    final states = <DynamicIslandActivity>[
      DynamicIslandActivity(
        kind: DynamicIslandActivityKind.idle,
        title: strings.islandIdle,
        metric: '${modules.enabledCount} ON',
      ),
      if (pomodoroOn) ...[
        DynamicIslandActivity(
          kind: DynamicIslandActivityKind.pomodoro,
          title: strings.islandPomodoro,
          metric: ref.watch(pomodoroProvider).formattedClock,
          progress: ref.watch(pomodoroProvider).isRunning
              ? ref.watch(pomodoroProvider).progress
              : 0.72,
        ),
      ],
      DynamicIslandActivity(
        kind: DynamicIslandActivityKind.alarmCountdown,
        title: alarmTitle,
        metric: alarmMetric,
        progress: nextAlarm != null ? 0.65 : 0.45,
      ),
      if (lanOn)
        DynamicIslandActivity(
          kind: DynamicIslandActivityKind.lanTransfer,
          title: strings.islandLan,
          metric: '0.8 ms',
          progress: 1.0,
        ),
    ];
    return states[_islandCycleIndex % states.length];
  }

  String _formatAlarmMetric(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final p = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $p';
  }

  Widget _buildBody(
    BuildContext context,
    AppStrings strings,
    ModuleRegistryState modules,
  ) {
    switch (_current) {
      case WorkspaceSection.modules:
        return const FeatureModulesScreen();
      case WorkspaceSection.notes:
        return const NotesScreen();
      case WorkspaceSection.tasks:
        return const TasksScreen();
      case WorkspaceSection.vibeCoder:
        return const VibeCoderScreen();
      case WorkspaceSection.workspace:
        return _WorkspaceOverview(
          section: _current,
          strings: strings,
          modules: modules,
          onOpenModules: () =>
              setState(() => _current = WorkspaceSection.modules),
        );
    }
  }
}

class _WorkspaceOverview extends ConsumerWidget {
  const _WorkspaceOverview({
    required this.section,
    required this.strings,
    required this.modules,
    required this.onOpenModules,
  });

  final WorkspaceSection section;
  final AppStrings strings;
  final ModuleRegistryState modules;
  final VoidCallback onOpenModules;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final tasks = ref.watch(_demoChecklistProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= MxcroMetrics.mobileBreakpoint;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Asymmetric Top Bento Row (62/38 split on desktop, stacked on mobile)
              LayoutBuilder(
                builder: (context, constraints) {
                  final stack = constraints.maxWidth < 740;
                  final heroBezel = MxcroDoubleBezelCard(
                    iridescentBorder: true,
                    elevated: true,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: ShapeDecoration(
                                color: tokens.accentMuted,
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                '${modules.activePreset.name.toUpperCase()} · ${modules.estimatedModuleRamMb.toStringAsFixed(1)} MB',
                                style: MxcroTypography.mono(
                                  color: tokens.accent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              LucideIcons300.pin,
                              size: 16,
                              color: tokens.accent,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          strings.workspaceHeadline,
                          style: textTheme.displaySmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          strings.workspaceLead,
                          style: textTheme.bodyLarge?.copyWith(
                            color: tokens.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            MxcroPillButton(
                              label: strings.configureModules,
                              leadingIcon: LucideIcons300.slidersHorizontal,
                              trailingIcon: LucideIcons300.arrowUpRight,
                              onPressed: onOpenModules,
                            ),
                            MxcroPillButton(
                              label: strings.languageLabel,
                              primary: false,
                              leadingIcon: LucideIcons300.languages,
                              onPressed: () => ref
                                  .read(appLanguageProvider.notifier)
                                  .toggle(),
                            ),
                            if (modules.isEnabled(
                                FeatureModuleId.desktopWidgets))
                              MxcroPillButton(
                                label: 'Desktop Widgets',
                                primary: false,
                                compact: true,
                                leadingIcon: LucideIcons300.pin,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const DesktopWidgetsScreen(),
                                  ),
                                ),
                              ),
                            if (modules.isEnabled(
                                FeatureModuleId.screenCapture))
                              MxcroPillButton(
                                label: 'Screen Snip',
                                primary: false,
                                compact: true,
                                leadingIcon: LucideIcons300.scissors,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const ScreenCaptureScreen(),
                                  ),
                                ),
                              ),
                            if (modules.isEnabled(
                                FeatureModuleId.clipboardHistory))
                              MxcroPillButton(
                                label: 'Clipboard',
                                primary: false,
                                compact: true,
                                leadingIcon: LucideIcons300.clipboardList,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ClipboardScreen(),
                                  ),
                                ),
                              ),
                            if (modules.isEnabled(FeatureModuleId.voiceMemos))
                              MxcroPillButton(
                                label: 'Voice Memos',
                                primary: false,
                                compact: true,
                                leadingIcon: LucideIcons300.mic,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const VoiceMemosScreen(),
                                  ),
                                ),
                              ),
                            if (modules.isEnabled(FeatureModuleId.lanSync) ||
                                modules.isEnabled(FeatureModuleId.cloudSync))
                              MxcroPillButton(
                                label: 'Sync & Backup',
                                primary: false,
                                compact: true,
                                leadingIcon: LucideIcons300.refreshCw,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ContinuityScreen(),
                                  ),
                                ),
                              ),
                            MxcroPillButton(
                              label: 'Spotlight',
                              primary: false,
                              compact: true,
                              leadingIcon: LucideIcons300.search,
                              onPressed: () => showDialog<void>(
                                context: context,
                                builder: (_) => const SpotlightPaletteDialog(),
                              ),
                            ),
                            MxcroPillButton(
                              label: 'Lock Vault',
                              primary: false,
                              compact: true,
                              leadingIcon: LucideIcons300.shield,
                              onPressed: () =>
                                  ref.read(vaultLockProvider.notifier).lock(),
                            ),
                            if (Platform.isWindows)
                              MxcroPillButton(
                                label: 'Tray Mode',
                                primary: false,
                                compact: true,
                                leadingIcon: LucideIcons300.minimize2,
                                onPressed: () => ref
                                    .read(desktopBridgeProvider)
                                    .minimizeToTray(),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );

                  final widgetPreview = MxcroDoubleBezelCard(
                    padding: const EdgeInsets.all(20),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DesktopWidgetsScreen(),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              LucideIcons300.lockKeyhole,
                              size: 15,
                              color: tokens.accent,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'DESKTOP PIN · LOCKED',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: MxcroTypography.mono(
                                  color: tokens.textMuted,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '12:00 PM',
                              style: MxcroTypography.mono(
                                color: tokens.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'XAU/USD Key Level Check',
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'சிறப்பு நினைவூட்டல் · Surface stays crisp across dark obsidian & alabaster glass.',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Icon(
                              LucideIcons300.bellRing,
                              size: 15,
                              color: MxcroColors.success,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Aurora Chime · Ready',
                              style: MxcroTypography.mono(
                                color: MxcroColors.success,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );

                  if (stack) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        heroBezel,
                        const SizedBox(height: 14),
                        widgetPreview,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: heroBezel),
                      const SizedBox(width: 16),
                      Expanded(flex: 4, child: widgetPreview),
                    ],
                  );
                },
              ),
              const SizedBox(height: 26),

              // Signature Checkbox Celebration Interactive Queue
              Text(strings.sampleTasksHeading, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(strings.stage1ChecklistNote, style: textTheme.bodyMedium),
              const SizedBox(height: 14),
              for (final task in tasks) ...[
                SignatureCheckboxTile(
                  title: task.title,
                  subtitle: task.subtitle,
                  tag: task.tag,
                  checked: task.done,
                  onPlayChime: () =>
                      ref.read(chimePlayerProvider).playCompletionChime(),
                  onToggle: (checked) => ref
                      .read(_demoChecklistProvider.notifier)
                      .toggle(task.id, checked),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.items,
    required this.current,
    required this.strings,
    required this.onSelect,
  });

  final List<(WorkspaceSection, String, IconData)> items;
  final WorkspaceSection current;
  final AppStrings strings;
  final ValueChanged<WorkspaceSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: 236,
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
      decoration: BoxDecoration(
        color: tokens.bezelOuter,
        border: Border(right: BorderSide(color: tokens.innerBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: tokens.accent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    LucideIcons300.sparkle,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.appTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'v1.0 Core',
                        style: MxcroTypography.mono(
                          color: tokens.textMuted,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          for (final (section, label, icon) in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: GestureDetector(
                onTap: () => onSelect(section),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: ShapeDecoration(
                    color: current == section
                        ? tokens.accentMuted
                        : Colors.transparent,
                    shape: RoundedSuperellipseBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: current == section
                            ? tokens.accent.withValues(alpha: 0.35)
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        size: 18,
                        color: current == section
                            ? tokens.accent
                            : tokens.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontFamilyFallback: const ['NotoSansTamil'],
                            fontSize: 13.5,
                            fontWeight: current == section
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: current == section
                                ? tokens.textPrimary
                                : tokens.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const Spacer(),
          Text(
            'MXCRO Desk · Complete Suite',
            style: MxcroTypography.mono(
              color: tokens.textMuted,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileBottomBar extends StatelessWidget {
  const _MobileBottomBar({
    required this.items,
    required this.current,
    required this.onSelect,
  });

  final List<(WorkspaceSection, String, IconData)> items;
  final WorkspaceSection current;
  final ValueChanged<WorkspaceSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return MxcroGlassSurface(
      borderRadius: 0,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (final (section, label, icon) in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(section),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 20,
                        color: current == section
                            ? tokens.accent
                            : tokens.textSecondary,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontFamilyFallback: const ['NotoSansTamil'],
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: current == section
                              ? tokens.accent
                              : tokens.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
