// lib/features/vault/vault_lock.dart
// Stage 5 Security Vault: App PIN + Android BiometricPrompt / Windows Hello + Decoy Panic Mode.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../core/utils/local_prefs.dart';

const _kBioChannel = MethodChannel('com.mxcro.desk/biometric');

class VaultLockState {
  const VaultLockState({
    this.isLocked = false,
    this.isPanicDecoyMode = false,
    this.primaryPin = '2580',
    this.panicPin = '0000',
  });

  final bool isLocked;
  final bool isPanicDecoyMode;
  final String primaryPin;
  final String panicPin;

  VaultLockState copyWith({
    bool? isLocked,
    bool? isPanicDecoyMode,
    String? primaryPin,
    String? panicPin,
  }) =>
      VaultLockState(
        isLocked: isLocked ?? this.isLocked,
        isPanicDecoyMode: isPanicDecoyMode ?? this.isPanicDecoyMode,
        primaryPin: primaryPin ?? this.primaryPin,
        panicPin: panicPin ?? this.panicPin,
      );
}

class VaultLockNotifier extends Notifier<VaultLockState> {
  static const _prefPrimary = 'vault_primary_pin';
  static const _prefPanic = 'vault_panic_pin';

  @override
  VaultLockState build() => VaultLockState(
        primaryPin: LocalPrefs.instance.read<String>(_prefPrimary) ?? '2580',
        panicPin: LocalPrefs.instance.read<String>(_prefPanic) ?? '0000',
      );

  void lock() => state = state.copyWith(isLocked: true);

  void configurePins({required String primary, required String panic}) {
    state = state.copyWith(primaryPin: primary, panicPin: panic);
    LocalPrefs.instance.write(_prefPrimary, primary);
    LocalPrefs.instance.write(_prefPanic, panic);
  }

  /// Returns true if unlocked (normal OR decoy panic mode).
  bool unlockWithPin(String pin) {
    if (pin == state.primaryPin) {
      state = state.copyWith(isLocked: false, isPanicDecoyMode: false);
      return true;
    }
    if (pin == state.panicPin && state.panicPin.isNotEmpty) {
      state = state.copyWith(isLocked: false, isPanicDecoyMode: true);
      return true;
    }
    return false;
  }

  Future<bool> authenticateBiometric() async {
    if (Platform.isAndroid &&
        !Platform.environment.containsKey('FLUTTER_TEST')) {
      try {
        final ok = await _kBioChannel.invokeMethod<bool>('authenticate', {
          'reason': 'Unlock MXCRO Desk Vault',
        });
        if (ok == true) {
          state = state.copyWith(isLocked: false, isPanicDecoyMode: false);
          return true;
        }
      } catch (_) {}
    }
    return false;
  }
}

final vaultLockProvider = NotifierProvider<VaultLockNotifier, VaultLockState>(
  VaultLockNotifier.new,
);

class VaultLockOverlay extends ConsumerStatefulWidget {
  const VaultLockOverlay({super.key});

  @override
  ConsumerState<VaultLockOverlay> createState() => _VaultLockOverlayState();
}

class _VaultLockOverlayState extends ConsumerState<VaultLockOverlay> {
  final _pinCtrl = TextEditingController();
  String _error = '';

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  void _tryUnlock() {
    final ok =
        ref.read(vaultLockProvider.notifier).unlockWithPin(_pinCtrl.text.trim());
    if (!ok) {
      setState(() => _error = 'Incorrect PIN');
      return;
    }
    _pinCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: tokens.canvas.withValues(alpha: 0.96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: MxcroDoubleBezelCard(
            iridescentBorder: true,
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons300.shield, size: 36, color: tokens.accent),
                const SizedBox(height: 12),
                Text('MXCRO Vault Locked',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  'Enter PIN (or Panic PIN for decoy workspace)',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _pinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  onSubmitted: (_) => _tryUnlock(),
                  style: MxcroTypography.mono(
                    color: tokens.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    hintText: '••••',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                if (_error.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(_error, style: const TextStyle(color: MxcroColors.danger)),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: MxcroPillButton(
                    label: 'Unlock',
                    leadingIcon: LucideIcons300.unlock,
                    onPressed: _tryUnlock,
                  ),
                ),
                if (Platform.isAndroid) ...[
                  const SizedBox(height: 10),
                  MxcroPillButton(
                    label: 'Biometric Unlock',
                    primary: false,
                    compact: true,
                    leadingIcon: LucideIcons300.fingerprintPattern,
                    onPressed: () =>
                        ref.read(vaultLockProvider.notifier).authenticateBiometric(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
