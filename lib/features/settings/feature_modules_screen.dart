import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/desktop/desktop_bridge.dart';
import '../../core/hotkeys/hotkey_registry.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/modules/feature_module.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../vault/vault_lock.dart';

final _processWorkingSetProvider = FutureProvider.autoDispose<double>((ref) {
  ref.watch(moduleRegistryProvider);
  return ref.read(desktopBridgeProvider).getWorkingSetMb();
});

/// Settings -> Feature Modules screen implementing the Zero-Load Off-Switch,
/// 1-click preset profiles, theme override, and bilingual Tamil/English toggle.
class FeatureModulesScreen extends ConsumerWidget {
  const FeatureModulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final strings = ref.watch(appStringsProvider);
    final registry = ref.watch(moduleRegistryProvider);
    final controller = ref.read(moduleRegistryProvider.notifier);
    final themePref = ref.watch(themePreferenceProvider);
    final activePreset = registry.activePreset;
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= MxcroMetrics.mobileBreakpoint;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + live budget summary
              Text(strings.modulesHeading, style: textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                strings.modulesSubtitle,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),

              // Budget & Preferences Bento Strip
              LayoutBuilder(
                builder: (context, constraints) {
                  final stack = constraints.maxWidth < 700;
                  final summaryCard = MxcroDoubleBezelCard(
                    elevated: true,
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Expanded(
                          child: _MetricTile(
                            label: strings.activeModulesLabel,
                            value:
                                '${registry.enabledCount}/${FeatureModuleId.values.length}',
                            accent: tokens.accent,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: tokens.innerBorder,
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: _MetricTile(
                              label: strings.estimatedRamLabel,
                              value: Platform.isWindows
                                  ? '${registry.estimatedModuleRamMb.toStringAsFixed(1)} MB (${(ref.watch(_processWorkingSetProvider).value ?? 0.0).toStringAsFixed(0)} MB OS)'
                                  : '${registry.estimatedModuleRamMb.toStringAsFixed(1)} MB',
                              accent: registry.estimatedModuleRamMb == 0
                                  ? MxcroColors.success
                                  : tokens.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );

                  final appearanceCard = MxcroDoubleBezelCard(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _SegmentChoice<MxcroThemePreference>(
                          selected: themePref,
                          items: [
                            (
                              MxcroThemePreference.dark,
                              strings.themeDark,
                              LucideIcons300.moon,
                            ),
                            (
                              MxcroThemePreference.light,
                              strings.themeLight,
                              LucideIcons300.sun,
                            ),
                            (
                              MxcroThemePreference.system,
                              strings.themeSystem,
                              LucideIcons300.monitor,
                            ),
                          ],
                          onChanged: (pref) => ref
                              .read(themePreferenceProvider.notifier)
                              .setPreference(pref),
                        ),
                        MxcroPillButton(
                          label: strings.languageLabel,
                          compact: true,
                          primary: false,
                          leadingIcon: LucideIcons300.languages,
                          onPressed: () =>
                              ref.read(appLanguageProvider.notifier).toggle(),
                        ),
                      ],
                    ),
                  );

                  if (stack) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        summaryCard,
                        const SizedBox(height: 12),
                        appearanceCard,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(flex: 5, child: summaryCard),
                      const SizedBox(width: 14),
                      Expanded(flex: 6, child: appearanceCard),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // 1-Click Preset Profiles
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _PresetChip(
                    label: strings.presetLite,
                    subtitle: '0 MB extras',
                    icon: LucideIcons300.feather,
                    selected: activePreset == ModulePresetProfile.lite,
                    onTap: () =>
                        controller.applyPreset(ModulePresetProfile.lite),
                  ),
                  _PresetChip(
                    label: strings.presetFocus,
                    subtitle: 'Widgets + Pomodoro',
                    icon: LucideIcons300.target,
                    selected: activePreset == ModulePresetProfile.focus,
                    onTap: () =>
                        controller.applyPreset(ModulePresetProfile.focus),
                  ),
                  _PresetChip(
                    label: strings.presetPro,
                    subtitle: 'All Tools Active',
                    icon: LucideIcons300.terminal,
                    selected: activePreset == ModulePresetProfile.vibeCoderPro,
                    onTap: () => controller
                        .applyPreset(ModulePresetProfile.vibeCoderPro),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Individual Module Toggle Grid (2-col desktop, 1-col mobile)
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 740 ? 2 : 1;
                  const gap = 14.0;
                  final itemWidth =
                      (constraints.maxWidth - (cols - 1) * gap) / cols;

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final module in FeatureModuleId.values)
                        SizedBox(
                          width: itemWidth,
                          child: _ModuleToggleCard(
                            module: module,
                            enabled: registry.isEnabled(module),
                            runtimeLoaded: registry.isRuntimeLoaded(module),
                            strings: strings,
                            onChanged: (val) async {
                              await controller.toggleModule(module, val);
                              await ref
                                  .read(hotkeyRegistryProvider.notifier)
                                  .syncWithModules(
                                      ref.read(moduleRegistryProvider));
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              const _HotkeysSettingsSection(),
              const SizedBox(height: 18),
              const _VaultSecuritySection(),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(
          value,
          style: MxcroTypography.mono(
            color: accent,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: ShapeDecoration(
          color: selected ? tokens.accentMuted : tokens.surface,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? tokens.accent : tokens.outerBorder,
              width: selected ? 1.4 : 1,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? tokens.accent : tokens.textSecondary,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontFamilyFallback: const ['NotoSansTamil'],
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: MxcroTypography.mono(
                    color: selected ? tokens.accent : tokens.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleToggleCard extends StatelessWidget {
  const _ModuleToggleCard({
    required this.module,
    required this.enabled,
    required this.runtimeLoaded,
    required this.strings,
    required this.onChanged,
  });

  final FeatureModuleId module;
  final bool enabled;
  final bool runtimeLoaded;
  final AppStrings strings;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return MxcroDoubleBezelCard(
      outerRadius: MxcroMetrics.compactOuterRadius,
      bezelInset: 3,
      padding: const EdgeInsets.all(16),
      iridescentBorder: enabled && module == FeatureModuleId.desktopWidgets,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              color: enabled ? tokens.accentMuted : tokens.bezelOuter,
            ),
            child: Icon(
              _iconFor(module),
              size: 18,
              color: enabled ? tokens.accent : tokens.textMuted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.moduleTitle(module),
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  strings.moduleDescription(module),
                  style: textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _TagBadge(
                      text: enabled
                          ? (module.isLazy
                              ? '${strings.lazyBadge} · 0 MB idle'
                              : '+${module.idleRamMb.toStringAsFixed(1)} MB')
                          : '0 MB · Unloaded',
                      active: enabled,
                      isSuccess: !enabled || module.isLazy,
                    ),
                    if (module.isDesktopOnly)
                      _TagBadge(
                        text: strings.desktopOnlyBadge,
                        active: false,
                        isSuccess: false,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: enabled,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  IconData _iconFor(FeatureModuleId id) {
    switch (id) {
      case FeatureModuleId.desktopWidgets:
        return LucideIcons300.pin;
      case FeatureModuleId.screenCapture:
        return LucideIcons300.scissors;
      case FeatureModuleId.clipboardHistory:
        return LucideIcons300.clipboardList;
      case FeatureModuleId.ocrAndQr:
        return LucideIcons300.scan;
      case FeatureModuleId.lanSync:
        return LucideIcons300.wifi;
      case FeatureModuleId.cloudSync:
        return LucideIcons300.cloud;
      case FeatureModuleId.vibeCoderTools:
        return LucideIcons300.braces;
      case FeatureModuleId.pomodoroFocus:
        return LucideIcons300.timer;
      case FeatureModuleId.voiceMemos:
        return LucideIcons300.mic;
      case FeatureModuleId.knowledgeGraph:
        return LucideIcons300.gitFork;
    }
  }
}

class _TagBadge extends StatelessWidget {
  const _TagBadge({
    required this.text,
    required this.active,
    required this.isSuccess,
  });

  final String text;
  final bool active;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = isSuccess
        ? MxcroColors.success
        : (active ? tokens.accent : tokens.textMuted);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
      ),
      child: Text(
        text,
        style: MxcroTypography.mono(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SegmentChoice<T> extends StatelessWidget {
  const _SegmentChoice({
    required this.selected,
    required this.items,
    required this.onChanged,
  });

  final T selected;
  final List<(T, String, IconData)> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tokens.bezelOuter,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Wrap(
          spacing: 2,
          runSpacing: 4,
          children: [
            for (final (value, label, icon) in items)
              GestureDetector(
                onTap: () => onChanged(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: ShapeDecoration(
                    color: selected == value ? tokens.surfaceElevated : null,
                    shape: const StadiumBorder(),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 13,
                        color: selected == value
                            ? tokens.accent
                            : tokens.textMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontFamilyFallback: const ['NotoSansTamil'],
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected == value
                              ? tokens.textPrimary
                              : tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HotkeysSettingsSection extends ConsumerWidget {
  const _HotkeysSettingsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final hotkeys = ref.watch(hotkeyRegistryProvider);
    final modules = ref.watch(moduleRegistryProvider);

    return MxcroDoubleBezelCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(LucideIcons300.keyboard, size: 18, color: tokens.accent),
              Text(
                'Global System Hotkeys (Windows)',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (Platform.isWindows) ...[
                MxcroPillButton(
                  label: 'Reset Keys',
                  compact: true,
                  primary: false,
                  onPressed: () => ref
                      .read(hotkeyRegistryProvider.notifier)
                      .resetDefaults(modules),
                ),
                MxcroPillButton(
                  label: 'PrtSc Settings',
                  compact: true,
                  primary: false,
                  onPressed: () =>
                      ref.read(desktopBridgeProvider).openPrtScSettings(),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Tap any shortcut to record a new key combo. Disabled modules unregister automatically.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final binding in hotkeys.values)
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => _HotkeyRecorderDialog(binding: binding),
                  ),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: ShapeDecoration(
                      color: tokens.bezelOuter,
                      shape: RoundedSuperellipseBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: binding.hasConflict
                              ? MxcroColors.danger
                              : tokens.innerBorder,
                        ),
                      ),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          binding.action.title,
                          style: TextStyle(
                            color: tokens.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: ShapeDecoration(
                            color: tokens.accentMuted,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            binding.label,
                            style: MxcroTypography.mono(
                              color: tokens.accent,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                        if (binding.action == HotkeyActionId.screenSnip &&
                            !modules.isEnabled(FeatureModuleId.screenCapture))
                          Text(
                            'OFF',
                            style: MxcroTypography.mono(
                              color: tokens.textMuted,
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HotkeyRecorderDialog extends ConsumerStatefulWidget {
  const _HotkeyRecorderDialog({required this.binding});

  final HotkeyBinding binding;

  @override
  ConsumerState<_HotkeyRecorderDialog> createState() =>
      _HotkeyRecorderDialogState();
}

class _HotkeyRecorderDialogState extends ConsumerState<_HotkeyRecorderDialog> {
  final _focusNode = FocusNode();
  late int _mods;
  late int _vk;
  late String _label;
  HotkeyActionId? _conflict;

  @override
  void initState() {
    super.initState();
    _mods = widget.binding.modifiers;
    _vk = widget.binding.vk;
    _label = widget.binding.label;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.controlLeft ||
        k == LogicalKeyboardKey.controlRight ||
        k == LogicalKeyboardKey.altLeft ||
        k == LogicalKeyboardKey.altRight ||
        k == LogicalKeyboardKey.shiftLeft ||
        k == LogicalKeyboardKey.shiftRight ||
        k == LogicalKeyboardKey.metaLeft ||
        k == LogicalKeyboardKey.metaRight) {
      return;
    }

    final kb = HardwareKeyboard.instance;
    var mods = 0;
    final parts = <String>[];
    if (kb.isControlPressed) {
      mods |= Win32Modifiers.ctrl;
      parts.add('Ctrl');
    }
    if (kb.isAltPressed) {
      mods |= Win32Modifiers.alt;
      parts.add('Alt');
    }
    if (kb.isShiftPressed) {
      mods |= Win32Modifiers.shift;
      parts.add('Shift');
    }

    final vk = _mapLogicalToVk(k);
    if (vk == null) return;
    final keyName = _keyLabel(k);
    parts.add(keyName);
    final label = parts.join(' + ');

    final conflict = ref
        .read(hotkeyRegistryProvider.notifier)
        .findConflict(widget.binding.action, mods, vk);
    setState(() {
      _mods = mods;
      _vk = vk;
      _label = label;
      _conflict = conflict;
    });
  }

  int? _mapLogicalToVk(LogicalKeyboardKey k) {
    if (k == LogicalKeyboardKey.space) return 0x20;
    if (k == LogicalKeyboardKey.printScreen) return 0x2C;
    final id = k.keyId;
    // ASCII letters a..z
    if (id >= 0x61 && id <= 0x7A) return id - 0x20;
    // Digits 0..9
    if (id >= 0x30 && id <= 0x39) return id;
    return null;
  }

  String _keyLabel(LogicalKeyboardKey k) {
    if (k == LogicalKeyboardKey.space) return 'Space';
    if (k == LogicalKeyboardKey.printScreen) return 'PrtSc';
    return k.keyLabel.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AlertDialog(
      backgroundColor: tokens.surfaceElevated,
      title: Text(
        'Rebind: ${widget.binding.action.title}',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      content: KeyboardListener(
        focusNode: _focusNode,
        onKeyEvent: _onKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Press a shortcut combination (e.g. Ctrl + Alt + K):',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: ShapeDecoration(
                color: tokens.bezelOuter,
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: _conflict != null
                        ? MxcroColors.danger
                        : tokens.accent,
                  ),
                ),
              ),
              child: Text(
                _label,
                textAlign: TextAlign.center,
                style: MxcroTypography.mono(
                  color: _conflict != null ? MxcroColors.danger : tokens.accent,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (_conflict != null) ...[
              const SizedBox(height: 8),
              Text(
                'Conflict with "${_conflict!.title}"',
                style: const TextStyle(color: MxcroColors.danger, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        MxcroPillButton(
          label: 'Save Shortcut',
          compact: true,
          onPressed: _conflict != null
              ? null
              : () async {
                  await ref.read(hotkeyRegistryProvider.notifier).rebind(
                        widget.binding.action,
                        modifiers: _mods,
                        vk: _vk,
                        label: _label,
                      );
                  if (context.mounted) Navigator.of(context).pop();
                },
        ),
      ],
    );
  }
}

class _VaultSecuritySection extends ConsumerStatefulWidget {
  const _VaultSecuritySection();

  @override
  ConsumerState<_VaultSecuritySection> createState() =>
      _VaultSecuritySectionState();
}

class _VaultSecuritySectionState extends ConsumerState<_VaultSecuritySection> {
  late final TextEditingController _primaryCtrl;
  late final TextEditingController _panicCtrl;
  String _savedNotice = '';

  @override
  void initState() {
    super.initState();
    final v = ref.read(vaultLockProvider);
    _primaryCtrl = TextEditingController(text: v.primaryPin);
    _panicCtrl = TextEditingController(text: v.panicPin);
  }

  @override
  void dispose() {
    _primaryCtrl.dispose();
    _panicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return MxcroDoubleBezelCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(LucideIcons300.shield, size: 18, color: tokens.accent),
              Text(
                'Security Vault & Panic Decoy PINs',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              MxcroPillButton(
                label: 'Lock Now',
                compact: true,
                primary: false,
                leadingIcon: LucideIcons300.lock,
                onPressed: () => ref.read(vaultLockProvider.notifier).lock(),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Entering Panic Decoy PIN unlocks a clean workspace with .env secrets completely hidden.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 155,
                child: TextField(
                  controller: _primaryCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Primary Vault PIN',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 155,
                child: TextField(
                  controller: _panicCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Panic Decoy PIN',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              MxcroPillButton(
                label: 'Update PINs',
                compact: true,
                onPressed: () {
                  final p1 = _primaryCtrl.text.trim();
                  final p2 = _panicCtrl.text.trim();
                  if (p1.length < 4 || p1 == p2) {
                    setState(() => _savedNotice =
                        'Primary PIN must be 4+ chars and differ from Panic PIN.');
                    return;
                  }
                  ref
                      .read(vaultLockProvider.notifier)
                      .configurePins(primary: p1, panic: p2);
                  setState(() => _savedNotice = 'Vault PINs saved locally.');
                },
              ),
            ],
          ),
          if (_savedNotice.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              _savedNotice,
              style: MxcroTypography.mono(color: tokens.accent, fontSize: 11.5),
            ),
          ],
        ],
      ),
    );
  }
}
