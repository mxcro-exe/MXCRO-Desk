// lib/data/db/database_provider.dart
// Global Riverpod providers for the Drift database connection.
// The database is opened ONCE in main() and injected via ProviderScope override.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'mxcro_database.dart';

/// Tracks whether [databaseProvider] has been initialized/overridden in the
/// current [ProviderScope]. Allows Stage 1 headless shell tests to run safely
/// without needing a live database while full app + Stage 2/3 runs enable DB hooks.
final hasDatabaseProvider = Provider<bool>((ref) => false);

/// Overridden in main() after [openDatabase()] completes.
/// Never read this before the override is set — it throws intentionally.
final databaseProvider = Provider<MxcroDatabase>(
  (ref) => throw StateError(
    'databaseProvider must be overridden in ProviderScope before use.',
  ),
);
