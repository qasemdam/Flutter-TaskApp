import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../task.dart';
import '../services/task_storage.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'task_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> tasks = [];

  @override
  void initState() {
    super.initState();
    tasks = TaskStorage.getTasks();
  }

  Future<void> openAddScreen() async {
    Task? newTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );

    if (!mounted || newTask == null) return;
    try {
      await TaskStorage.addTask(newTask);
      if (!mounted) return;
      setState(() {
        tasks.add(newTask);
      });

      final scheduled = await NotificationService.scheduleTask(newTask);
      if (!scheduled && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ المهمة، لكن تعذّر تفعيل التنبيه'),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Task save failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تعذّر حفظ المهمة')));
    }
  }

  Future<void> toggleTask(Task task) async {
    task.isCompleted = !task.isCompleted;

    try {
      await TaskStorage.updateTask(task);

      if (!mounted) return;
      setState(() {});
    } catch (e) {
      task.isCompleted = !task.isCompleted;

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تعذر تحديث المهمة')));
      return;
    }

    // عند الإكمال يُلغى التنبيه، وعند إعادة الفتح يُجدول إن كان الموعد قادمًا.
    final scheduled = await NotificationService.scheduleTask(task);
    if (!scheduled && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحديث المهمة، لكن تعذّر تحديث التنبيه'),
        ),
      );
    }
  }

  Future<void> openDetails(Task task) async {
    bool? shouldDelete = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailsScreen(
          task: task,
          onEdit: (updatedTask) async {
            updatedTask.id = task.id;
            await TaskStorage.updateTask(updatedTask);

            if (!mounted) return;
            setState(() {
              int index = tasks.indexOf(task);
              if (index != -1) {
                tasks[index] = updatedTask;
              }
            });

            final scheduled = await NotificationService.scheduleTask(
              updatedTask,
            );
            if (!scheduled && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم حفظ التعديل، لكن تعذّر تحديث التنبيه'),
                ),
              );
            }
          },
        ),
      ),
    );

    if (!mounted || shouldDelete != true) return;

    try {
      await TaskStorage.deleteTask(task);

      if (!mounted) return;
      setState(() {
        tasks.remove(task);
      });

      try {
        await NotificationService.cancelTask(task);
      } catch (e) {
        debugPrint('تعذر إلغاء تنبيه المهمة المحذوفة: $e');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تعذر حذف المهمة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'قائمة المهام',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue.shade200,
      ),
      body: tasks.isEmpty
          ? const Center(
              child: Text(
                'لا توجد مهام بعد',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            )
          : ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                Task task = tasks[index];

                return TaskCard(
                  title: task.title,
                  description: task.description,
                  reminderAt: task.reminderAt,
                  isCompleted: task.isCompleted,
                  onToggle: () {
                    toggleTask(task);
                  },
                  onTap: () {
                    openDetails(task);
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddScreen,
        child: const Icon(Icons.add),
        backgroundColor: Colors.blue.shade300,
      ),
    );
  }
}
