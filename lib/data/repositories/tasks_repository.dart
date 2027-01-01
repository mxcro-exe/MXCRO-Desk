// lib/data/repositories/tasks_repository.dart

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../db/database_provider.dart';
import '../db/mxcro_database.dart';

const _uuid = Uuid();

final tasksRepoProvider = Provider<TasksRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return TasksRepository(db.tasksDao);
});

class TasksRepository {
  TasksRepository(this._tasksDao);

  final TasksDao _tasksDao;

  Stream<List<Task>> watchAll({bool includeCompleted = false}) =>
      _tasksDao.watchAll(includeCompleted: includeCompleted);

  Stream<List<Task>> watchSubtasks(String parentId) =>
      _tasksDao.watchSubtasks(parentId);

  Future<String> create({
    required String title,
    String notes = '',
    List<String> tags = const [],
    int priority = 0,
    String? dueDate,
    String? rrule,
    String? parentId,
    String folderPath = '',
  }) async {
    final id = _uuid.v4();
    await _tasksDao.upsert(TasksCompanion.insert(
      id: id,
      title: title,
      notes: Value(notes),
      tagsJson: Value(jsonEncode(tags)),
      priority: Value(priority),
      dueDate: Value(dueDate),
      rrule: Value(rrule),
      parentId: Value(parentId),
      folderPath: Value(folderPath),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    ));
    return id;
  }

  Future<void> complete(String id) => _tasksDao.complete(id);
  Future<void> toggleComplete(String id, bool completed) =>
      _tasksDao.toggleComplete(id, completed);
  Future<void> delete(String id) => _tasksDao.deleteTask(id);
  Future<void> reorder(List<String> orderedIds) =>
      _tasksDao.reorder(orderedIds);

  Future<void> update(
    String id, {
    String? title,
    String? notes,
    List<String>? tags,
    int? priority,
    String? dueDate,
    String? rrule,
  }) =>
      _tasksDao.upsert(TasksCompanion(
        id: Value(id),
        title: title != null ? Value(title) : const Value.absent(),
        notes: notes != null ? Value(notes) : const Value.absent(),
        tagsJson:
            tags != null ? Value(jsonEncode(tags)) : const Value.absent(),
        priority: priority != null ? Value(priority) : const Value.absent(),
        dueDate: dueDate != null ? Value(dueDate) : const Value.absent(),
        rrule: rrule != null ? Value(rrule) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ));
}
