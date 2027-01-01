// lib/features/tasks/tasks_notifier.dart
// Riverpod 3.x Notifier for Tasks — Drift-stream backed, NLP-driven quick-add + alarm.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/alarm/alarm_engine.dart';
import '../../core/nlp/nlp_parser.dart';
import '../../data/db/mxcro_database.dart';
import '../../data/repositories/tasks_repository.dart';

const _uuid = Uuid();

final tasksProvider = StreamProvider<List<Task>>((ref) {
  final repo = ref.watch(tasksRepoProvider);
  return repo.watchAll(includeCompleted: false);
});

final allTasksProvider = StreamProvider<List<Task>>((ref) {
  final repo = ref.watch(tasksRepoProvider);
  return repo.watchAll(includeCompleted: true);
});

class TasksNotifier extends Notifier<void> {
  @override
  void build() {}

  /// Parse NLP input and create task + optional scheduled alarm.
  Future<NlpResult> quickAdd(
    String input, {
    String ringtonePath = 'aurora_chime.wav',
  }) async {
    final result = MxcroNlpParser.parse(input);
    final repo = ref.read(tasksRepoProvider);
    final alarmEngine = ref.read(alarmEngineProvider);

    final taskId = await repo.create(
      title: result.title,
      tags: result.tags,
      priority: result.priority,
      dueDate: result.dueDate?.toIso8601String(),
      rrule: result.rrule,
    );

    if (result.dueDate != null) {
      await alarmEngine.schedule(
        alarmId: _uuid.v4(),
        linkedTaskId: taskId,
        title: result.title,
        body: result.tags.isNotEmpty ? '#${result.tags.join(' #')}' : '',
        fireAt: result.dueDate!,
        alertMode: result.priority >= 3 ? 'persistent_alarm' : 'gentle_ping',
        ringtonePath: ringtonePath,
        rrule: result.rrule ?? '',
      );
    }

    return result;
  }

  Future<void> toggleComplete(String id, bool completed) =>
      ref.read(tasksRepoProvider).toggleComplete(id, completed);

  Future<void> complete(String id) =>
      ref.read(tasksRepoProvider).complete(id);

  Future<void> delete(String id) =>
      ref.read(tasksRepoProvider).delete(id);

  Future<void> reorder(List<String> orderedIds) =>
      ref.read(tasksRepoProvider).reorder(orderedIds);
}

final tasksNotifierProvider = NotifierProvider<TasksNotifier, void>(
  TasksNotifier.new,
);
