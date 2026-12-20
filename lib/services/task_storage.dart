import 'package:hive_flutter/hive_flutter.dart';

import '../task.dart';

class TaskStorage {
  static final Box box = Hive.box('tasks');

  static List<Task> getTasks() {
    List<Task> tasks = [];

    for (final key in box.keys) {
      final data = box.get(key);

      if (key is int && data is Map) {
        tasks.add(Task.fromMap(key, Map<String, dynamic>.from(data)));
      }
    }

    return tasks;
  }

  static Future<void> addTask(Task task) async {
    int id = await box.add(task.toMap());
    task.id = id;
  }

  static Future<void> updateTask(Task task) async {
    await box.put(task.id, task.toMap());
  }

  static Future<void> deleteTask(Task task) async {
    await box.delete(task.id);
  }
}
