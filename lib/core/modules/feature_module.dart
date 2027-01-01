import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/local_prefs.dart';

/// All modular subsystems that can be toggled at runtime with zero idle load
/// when switched off ("Zero-Load Off-Switch").
enum FeatureModuleId {
  desktopWidgets(
    id: 'desktop_widgets',
    idleRamMb: 18.0,
    isLazy: false,
    isDesktopOnly: true,
    defaultEnabled: true,
  ),
  screenCapture(
    id: 'screen_capture',
    idleRamMb: 2.5,
    isLazy: false,
    isDesktopOnly: true,
    defaultEnabled: true,
  ),
  clipboardHistory(
    id: 'clipboard_history',
    idleRamMb: 3.0,
    isLazy: false,
    isDesktopOnly: true,
    defaultEnabled: false,
  ),
  ocrAndQr(
    id: 'ocr_and_qr',
    idleRamMb: 0.0,
    isLazy: true,
    isDesktopOnly: false,
    defaultEnabled: true,
  ),
  lanSync(
    id: 'lan_sync',
    idleRamMb: 2.5,
    isLazy: false,
    isDesktopOnly: false,
    defaultEnabled: true,
  ),
  cloudSync(
    id: 'cloud_sync',
    idleRamMb: 3.8,
    isLazy: false,
    isDesktopOnly: false,
    defaultEnabled: false,
  ),
  vibeCoderTools(
    id: 'vibe_coder_tools',
    idleRamMb: 2.0,
    isLazy: false,
    isDesktopOnly: false,
    defaultEnabled: false,
  ),
  pomodoroFocus(
    id: 'pomodoro_focus',
    idleRamMb: 0.5,
    isLazy: false,
    isDesktopOnly: false,
    defaultEnabled: true,
  ),
  voiceMemos(
    id: 'voice_memos',
    idleRamMb: 0.0,
    isLazy: true,
    isDesktopOnly: false,
    defaultEnabled: false,
  ),
  knowledgeGraph(
    id: 'knowledge_graph',
    idleRamMb: 0.0,
    isLazy: true,
    isDesktopOnly: false,
    defaultEnabled: true,
  );

  const FeatureModuleId({
    required this.id,
    required this.idleRamMb,
    required this.isLazy,
    required this.isDesktopOnly,
    required this.defaultEnabled,
  });

  final String id;
  final double idleRamMb;
  final bool isLazy;
  final bool isDesktopOnly;
  final bool defaultEnabled;
}

/// One-click module preset profiles from Settings -> Feature Modules.
enum ModulePresetProfile {
  lite,
  focus,
  vibeCoderPro,
  custom,
}

/// Adapter implemented by every heavy subsystem (hotkeys, isolates, Win32 windows,
/// sockets, Supabase client) so turning a module OFF disposes all resources.
abstract interface class ModuleLifecycleAdapter {
  bool get isLoaded;
  Future<void> onLoad();
  Future<void> onUnload();
}

/// Recording adapter used by Stage 1 tests and runtime diagnostics to verify
/// zero-load unload transitions deterministically.
final class LifecycleProbeAdapter implements ModuleLifecycleAdapter {
  bool _loaded = false;
  int loadCount = 0;
  int unloadCount = 0;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> onLoad() async {
    if (_loaded) return;
    _loaded = true;
    loadCount++;
  }

  @override
  Future<void> onUnload() async {
    if (!_loaded) return;
    _loaded = false;
    unloadCount++;
  }
}

class ModuleRegistryState {
  const ModuleRegistryState({
    required this.enabledModules,
    required this.loadedAdapters,
    required this.isTransitioning,
    this.lastEventSummary,
  });

  factory ModuleRegistryState.initial() {
    return ModuleRegistryState(
      enabledModules: {
        for (final module in FeatureModuleId.values)
          module: module.defaultEnabled,
      },
      loadedAdapters: const {},
      isTransitioning: false,
    );
  }

  final Map<FeatureModuleId, bool> enabledModules;
  final Map<FeatureModuleId, bool> loadedAdapters;
  final bool isTransitioning;
  final String? lastEventSummary;

  bool isEnabled(FeatureModuleId id) => enabledModules[id] ?? false;

  bool isRuntimeLoaded(FeatureModuleId id) => loadedAdapters[id] ?? false;

  int get enabledCount =>
      enabledModules.values.where((enabled) => enabled).length;

  /// Base shell RAM footprint when minimized/active plus enabled resident modules.
  double get estimatedModuleRamMb {
    var total = 0.0;
    for (final module in FeatureModuleId.values) {
      if (isEnabled(module)) {
        total += module.idleRamMb;
      }
    }
    return total;
  }

  ModulePresetProfile get activePreset {
    if (_matchesSet(presetModules(ModulePresetProfile.lite))) {
      return ModulePresetProfile.lite;
    }
    if (_matchesSet(presetModules(ModulePresetProfile.focus))) {
      return ModulePresetProfile.focus;
    }
    if (_matchesSet(presetModules(ModulePresetProfile.vibeCoderPro))) {
      return ModulePresetProfile.vibeCoderPro;
    }
    return ModulePresetProfile.custom;
  }

  bool _matchesSet(Set<FeatureModuleId> expected) {
    for (final module in FeatureModuleId.values) {
      if (isEnabled(module) != expected.contains(module)) {
        return false;
      }
    }
    return true;
  }

  static Set<FeatureModuleId> presetModules(ModulePresetProfile profile) {
    switch (profile) {
      case ModulePresetProfile.lite:
        return const {};
      case ModulePresetProfile.focus:
        return const {
          FeatureModuleId.desktopWidgets,
          FeatureModuleId.screenCapture,
          FeatureModuleId.ocrAndQr,
          FeatureModuleId.lanSync,
          FeatureModuleId.pomodoroFocus,
          FeatureModuleId.knowledgeGraph,
        };
      case ModulePresetProfile.vibeCoderPro:
        return FeatureModuleId.values.toSet();
      case ModulePresetProfile.custom:
        return const {};
    }
  }

  ModuleRegistryState copyWith({
    Map<FeatureModuleId, bool>? enabledModules,
    Map<FeatureModuleId, bool>? loadedAdapters,
    bool? isTransitioning,
    String? lastEventSummary,
  }) {
    return ModuleRegistryState(
      enabledModules: enabledModules ?? this.enabledModules,
      loadedAdapters: loadedAdapters ?? this.loadedAdapters,
      isTransitioning: isTransitioning ?? this.isTransitioning,
      lastEventSummary: lastEventSummary ?? this.lastEventSummary,
    );
  }
}

/// Riverpod 3.x Notifier governing all runtime module lifecycles.
class ModuleRegistryController extends Notifier<ModuleRegistryState> {
  static const _prefKey = 'enabled_modules';
  final Map<FeatureModuleId, ModuleLifecycleAdapter> _adapters = {};

  @override
  ModuleRegistryState build() {
    ref.onDispose(_adapters.clear);
    final base = ModuleRegistryState.initial();
    final saved = LocalPrefs.instance.readMap(_prefKey);
    if (saved == null) return base;
    final restored = Map<FeatureModuleId, bool>.from(base.enabledModules);
    for (final m in FeatureModuleId.values) {
      final v = saved[m.id];
      if (v is bool) restored[m] = v;
    }
    return base.copyWith(enabledModules: restored);
  }

  void _persistEnabled(Map<FeatureModuleId, bool> map) {
    LocalPrefs.instance.write(
      _prefKey,
      {for (final e in map.entries) e.key.id: e.value},
    );
  }

  Future<void> registerAdapter(
    FeatureModuleId id,
    ModuleLifecycleAdapter adapter,
  ) async {
    _adapters[id] = adapter;
    if (state.isEnabled(id) && !adapter.isLoaded) {
      await adapter.onLoad();
    } else if (!state.isEnabled(id) && adapter.isLoaded) {
      await adapter.onUnload();
    }
    if (!ref.mounted) return;
    state = state.copyWith(
      loadedAdapters: {
        ...state.loadedAdapters,
        id: adapter.isLoaded,
      },
    );
  }

  Future<void> toggleModule(FeatureModuleId id, bool enabled) async {
    if (!ref.mounted || state.isEnabled(id) == enabled) return;
    final nextMap = Map<FeatureModuleId, bool>.from(state.enabledModules)
      ..[id] = enabled;

    state = state.copyWith(
      enabledModules: nextMap,
      isTransitioning: true,
    );

    final adapter = _adapters[id];
    var loadedNow = enabled;
    if (adapter != null) {
      if (enabled) {
        await adapter.onLoad();
      } else {
        await adapter.onUnload();
      }
      loadedNow = adapter.isLoaded;
    } else {
      loadedNow = false;
    }

    if (!ref.mounted) return;
    _persistEnabled(nextMap);
    state = state.copyWith(
      loadedAdapters: {
        ...state.loadedAdapters,
        id: loadedNow,
      },
      isTransitioning: false,
      lastEventSummary: '${id.id}:${enabled ? 'loaded' : 'unloaded'}',
    );
  }

  Future<void> applyPreset(ModulePresetProfile profile) async {
    if (!ref.mounted || profile == ModulePresetProfile.custom) return;
    final target = ModuleRegistryState.presetModules(profile);
    final nextEnabled = <FeatureModuleId, bool>{
      for (final module in FeatureModuleId.values)
        module: target.contains(module),
    };

    state = state.copyWith(
      enabledModules: nextEnabled,
      isTransitioning: true,
    );

    final nextLoaded = Map<FeatureModuleId, bool>.from(state.loadedAdapters);
    for (final module in FeatureModuleId.values) {
      if (!ref.mounted) return;
      final shouldEnable = target.contains(module);
      final adapter = _adapters[module];
      if (adapter != null) {
        if (shouldEnable && !adapter.isLoaded) {
          await adapter.onLoad();
        } else if (!shouldEnable && adapter.isLoaded) {
          await adapter.onUnload();
        }
        nextLoaded[module] = adapter.isLoaded;
      } else {
        nextLoaded[module] = false;
      }
    }

    if (!ref.mounted) return;
    _persistEnabled(nextEnabled);
    state = state.copyWith(
      loadedAdapters: nextLoaded,
      isTransitioning: false,
      lastEventSummary: 'preset:${profile.name}',
    );
  }
}

final moduleRegistryProvider =
    NotifierProvider<ModuleRegistryController, ModuleRegistryState>(
  ModuleRegistryController.new,
);
