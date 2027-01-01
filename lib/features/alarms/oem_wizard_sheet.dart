// lib/features/alarms/oem_wizard_sheet.dart
// Android OEM Reliability Wizard (Xiaomi MIUI/HyperOS, Oppo/Realme ColorOS,
// Vivo FuntouchOS, Samsung OneUI) + Windows wake diagnostics.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import 'alarms_notifier.dart';

class OemWizardSheet extends ConsumerWidget {
  const OemWizardSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final strings = ref.watch(appStringsProvider);
    final diagAsync = ref.watch(oemDiagnosticsProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: diagAsync.when(
          loading: () => const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text('Diagnostics unavailable: $e'),
          data: (diag) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: tokens.outerBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(LucideIcons300.shieldAlert,
                      size: 20, color: tokens.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      strings.oemWizardTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                diag.displayName,
                style: MxcroTypography.mono(
                  color: tokens.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              if (Platform.isWindows) ...[
                const _StatusRow(
                  ok: true,
                  title: 'In-Process High-Res Timer',
                  subtitle: 'Fires immediately while MXCRO Desk runs in active or tray mode.',
                ),
                const SizedBox(height: 8),
                const _StatusRow(
                  ok: true,
                  title: 'Windows Task Scheduler Wake Fallback',
                  subtitle:
                      'Alarms >= 2m ahead auto-register a one-shot schtasks entry (--alarm-id) so reminders survive app exit.',
                ),
              ] else ...[
                _StatusRow(
                  ok: diag.canScheduleExactAlarms,
                  title: 'Exact Alarm Permission (SCHEDULE_EXACT_ALARM)',
                  subtitle: diag.canScheduleExactAlarms
                      ? 'Granted — AlarmManager fires on exact second.'
                      : 'Restricted — tap below to enable Alarms & Reminders.',
                ),
                const SizedBox(height: 8),
                _StatusRow(
                  ok: diag.isIgnoringBatteryOptimizations,
                  title: 'Unrestricted Battery Mode',
                  subtitle: diag.isIgnoringBatteryOptimizations
                      ? 'Unrestricted — protected from Doze throttling.'
                      : 'Optimized — OEM battery killer may delay alarms.',
                ),
                const SizedBox(height: 8),
                const _StatusRow(
                  ok: true,
                  title: 'Zero Persistent Foreground Service + JobScheduler Guard',
                  subtitle:
                      'Uses built-in 15-min Android JobScheduler + BOOT_COMPLETED restore instead of battery-draining ongoing notifications.',
                ),
                const SizedBox(height: 14),
                Text(
                  _vendorGuidance(diag.vendor),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    MxcroPillButton(
                      label: 'Exact Alarm Access',
                      compact: true,
                      leadingIcon: LucideIcons300.alarmClockCheck,
                      onPressed: () async {
                        await OemDiagnostics.openExactAlarmSettings();
                        ref.invalidate(oemDiagnosticsProvider);
                      },
                    ),
                    MxcroPillButton(
                      label: 'Unrestricted Battery',
                      compact: true,
                      primary: false,
                      leadingIcon: LucideIcons300.batteryCharging,
                      onPressed: () async {
                        await OemDiagnostics.openBatterySettings();
                        ref.invalidate(oemDiagnosticsProvider);
                      },
                    ),
                    const MxcroPillButton(
                      label: 'Vendor Autostart',
                      compact: true,
                      primary: false,
                      leadingIcon: LucideIcons300.power,
                      onPressed: OemDiagnostics.openAutostartSettings,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _vendorGuidance(AndroidOemVendor vendor) {
    switch (vendor) {
      case AndroidOemVendor.xiaomi:
        return 'HyperOS / MIUI Tip: Enable "Autostart" and set Battery Saver to "No restrictions" so alarms fire after swiping MXCRO Desk from Recents.';
      case AndroidOemVendor.oppo:
        return 'ColorOS Tip: Enable "Allow Auto Launch" and "Allow Background Activity" under App Management -> Battery Usage.';
      case AndroidOemVendor.vivo:
        return 'FuntouchOS Tip: Enable "Autostart" in iManager / High Background Power Consumption.';
      case AndroidOemVendor.samsung:
        return 'OneUI Tip: Remove MXCRO Desk from Sleeping / Deep Sleeping Apps and set Battery to "Unrestricted".';
      case AndroidOemVendor.generic:
      case AndroidOemVendor.windows:
        return 'Keep Exact Alarms and Unrestricted Battery enabled for reliable wakeups.';
    }
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.ok,
    required this.title,
    required this.subtitle,
  });

  final bool ok;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = ok ? MxcroColors.success : MxcroColors.warning;
    return MxcroDoubleBezelCard(
      outerRadius: 16,
      bezelInset: 2,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            ok ? LucideIcons300.circleCheck : LucideIcons300.triangleAlert,
            size: 17,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: tokens.textSecondary, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
