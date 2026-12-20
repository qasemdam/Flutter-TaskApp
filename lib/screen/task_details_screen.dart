import 'package:flutter/material.dart';

import '../task.dart';
import 'add_task_screen.dart';

class TaskDetailsScreen extends StatelessWidget {
  final Task task;
  final Future<void> Function(Task) onEdit;

  const TaskDetailsScreen({
    super.key,
    required this.task,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل المهمة'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade200,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            task.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Text(
            task.description.isEmpty ? 'لا يوجد وصف' : task.description,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 25),
          const Divider(),
          const SizedBox(height: 15),
          Text('الأولوية: ${task.priority}'),
          const SizedBox(height: 15),
          Text(
            'الموعد: ${task.reminderAt.day}/${task.reminderAt.month}/${task.reminderAt.year} '
            '${TimeOfDay.fromDateTime(task.reminderAt).format(context)}',
          ),
          const SizedBox(height: 15),
          Text('الحالة: ${task.isCompleted ? 'مكتملة' : 'غير مكتملة'}'),
          const SizedBox(height: 30),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final updatedTask = await Navigator.push<Task>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddTaskScreen(task: task),
                      ),
                    );
                    if (updatedTask != null) {
                      await onEdit(updatedTask);
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    }
                  },
                  child: const Text('تعديل'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('حذف المهمة'),
                        content: const Text('هل تريد حذف هذه المهمة؟'),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: const Text('إلغاء'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext, true),
                            child: const Text('حذف'),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true && context.mounted) {
                      Navigator.pop(context, true);
                    }
                  },
                  child: const Text('حذف'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
