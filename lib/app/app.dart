import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/mxcro_theme.dart';
import '../features/vault/vault_lock.dart';
import '../features/workspace/workspace_shell.dart';

class MxcroDeskApp extends ConsumerWidget {
  const MxcroDeskApp({super.key, this.initialAlarmId});

  final String? initialAlarmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pref = ref.watch(themePreferenceProvider);
    final strings = ref.watch(appStringsProvider);
    final isLocked = ref.watch(vaultLockProvider).isLocked;

    final ThemeMode themeMode;
    switch (pref) {
      case MxcroThemePreference.dark:
        themeMode = ThemeMode.dark;
      case MxcroThemePreference.light:
        themeMode = ThemeMode.light;
      case MxcroThemePreference.system:
        themeMode = ThemeMode.system;
    }

    return MaterialApp(
      title: strings.appTitle,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: MxcroTheme.light(),
      darkTheme: MxcroTheme.dark(),
      home: Stack(
        children: [
          const MxcroWorkspaceShell(),
          if (isLocked) const VaultLockOverlay(),
        ],
      ),
    );
  }
}
