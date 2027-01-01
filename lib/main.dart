// lib/main.dart — Stage 2: bootstraps Drift DB on background isolate before runApp.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'data/db/database_provider.dart';
import 'data/db/mxcro_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LucideIcons.forceCompileTimeTreeShaking();

  // Open Drift DB on background isolate (WAL mode).
  // Takes ~80–120ms on first launch; subsequent opens ~15ms (WAL checkpoint).
  final db = await openDatabase();

  // Run 30-day trash purge and expired self-destruct purge silently.
  db.notesDao.purgeOldTrash().ignore();
  db.notesDao.purgeExpiredSelfDestruct().ignore();

  // Optionally handle --alarm-id CLI argument (Windows Task Scheduler launch).
  final args = Platform.executableArguments;
  final alarmArg = args.firstWhere(
    (a) => a.startsWith('--alarm-id='),
    orElse: () => '',
  );

  runApp(
    ProviderScope(
      overrides: [
        hasDatabaseProvider.overrideWithValue(true),
        databaseProvider.overrideWithValue(db),
      ],
      child: MxcroDeskApp(
        initialAlarmId: alarmArg.isEmpty
            ? null
            : alarmArg.replaceFirst('--alarm-id=', ''),
      ),
    ),
  );
}
