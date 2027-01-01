import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mxcro_desk/app/app.dart';
import 'package:mxcro_desk/core/l10n/app_strings.dart';
import 'package:mxcro_desk/core/modules/feature_module.dart';
import 'package:mxcro_desk/core/motion/mxcro_motion.dart';
import 'package:mxcro_desk/core/theme/mxcro_theme.dart';

Future<void> _pumpTransition(WidgetTester tester, [int millis = 420]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: millis));
}

void main() {
  group('Stage 1 - Modular Zero-Load Engine', () {
    test('toggling modules off unloads adapters and hits 0 MB in Lite Mode',
        () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final widgetProbe = LifecycleProbeAdapter();
      final vibeProbe = LifecycleProbeAdapter();
      final lanProbe = LifecycleProbeAdapter();

      final controller = container.read(moduleRegistryProvider.notifier);
      await controller.registerAdapter(
        FeatureModuleId.desktopWidgets,
        widgetProbe,
      );
      await controller.registerAdapter(
        FeatureModuleId.vibeCoderTools,
        vibeProbe,
      );
      await controller.registerAdapter(FeatureModuleId.lanSync, lanProbe);

      expect(widgetProbe.isLoaded, isTrue);
      expect(lanProbe.isLoaded, isTrue);
      expect(vibeProbe.isLoaded, isFalse);

      await controller.toggleModule(FeatureModuleId.desktopWidgets, false);
      expect(widgetProbe.isLoaded, isFalse);
      expect(widgetProbe.unloadCount, 1);

      await controller.applyPreset(ModulePresetProfile.vibeCoderPro);
      expect(widgetProbe.isLoaded, isTrue);
      expect(vibeProbe.isLoaded, isTrue);
      expect(lanProbe.isLoaded, isTrue);

      await controller.applyPreset(ModulePresetProfile.lite);
      final state = container.read(moduleRegistryProvider);
      expect(state.enabledCount, 0);
      expect(state.estimatedModuleRamMb, 0.0);
      expect(widgetProbe.isLoaded, isFalse);
      expect(vibeProbe.isLoaded, isFalse);
      expect(lanProbe.isLoaded, isFalse);
    });
  });

  group('Stage 1 - Apple Glass UI, Bilingual & Motion Verification', () {
    testWidgets(
        'renders desktop shell, hides disabled modules, and toggles Tamil + Light theme',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ProviderScope(child: MxcroDeskApp()),
      );
      await _pumpTransition(tester);

      // Dynamic Island & Workspace headline visible
      expect(find.byType(MxcroDynamicIsland), findsOneWidget);
      expect(find.text('Focused Workspace'), findsOneWidget);

      // Vibe-Coder nav is hidden when disabled by default
      expect(find.text('Vibe-Coder'), findsNothing);

      // Navigate to Modules and enable Vibe-Coder Pro preset
      await tester.tap(find.text('Modules'));
      await _pumpTransition(tester);
      await tester.tap(find.text('Vibe-Coder Pro'));
      await _pumpTransition(tester);

      expect(find.text('Vibe-Coder'), findsOneWidget);

      // Toggle Tamil language and Light theme
      await tester.tap(find.text('EN / தமிழ்'));
      await _pumpTransition(tester);
      expect(find.text('தொகுதி கட்டுப்பாடு (Zero-Load)'), findsOneWidget);

      await tester.tap(find.text('வெளிர் தீம்'));
      await _pumpTransition(tester);
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.light);

      // Switch back to Workspace & trigger Signature Checkbox Celebration
      await tester.tap(find.text('பணியிடம்'));
      await _pumpTransition(tester);
      await tester.tap(find.text('Check XAU/USD NY Open Liquidity Sweep'));
      await _pumpTransition(tester, 220);
      await _pumpTransition(tester, 500);

      expect(tester.takeException(), isNull);
    });

    testWidgets('collapses cleanly on mobile viewport without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ProviderScope(child: MxcroDeskApp()),
      );
      await _pumpTransition(tester);

      expect(find.byType(MxcroDynamicIsland), findsOneWidget);
      await tester.tap(find.text('Modules'));
      await _pumpTransition(tester);
      expect(find.text('Feature Modules'), findsOneWidget);
      await tester.tap(find.text('EN / தமிழ்'));
      await _pumpTransition(tester);
      expect(find.text('தொகுதி கட்டுப்பாடு (Zero-Load)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Stage 1 - Localization & Theme Providers', () {
    test('AppStrings switches cleanly between English and Tamil', () {
      const en = AppStrings(AppLanguage.en);
      const ta = AppStrings(AppLanguage.ta);
      expect(en.presetLite, 'Lite Mode');
      expect(ta.presetLite, 'லைட் முறை');
    });

    test('ThemeModeController cycles preferences cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themePreferenceProvider), MxcroThemePreference.dark);
      container.read(themePreferenceProvider.notifier).cycle();
      expect(
        container.read(themePreferenceProvider),
        MxcroThemePreference.light,
      );
      container.read(themePreferenceProvider.notifier).cycle();
      expect(
        container.read(themePreferenceProvider),
        MxcroThemePreference.system,
      );
    });
  });
}
