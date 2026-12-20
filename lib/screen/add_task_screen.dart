import 'package:flutter/material.dart';

import '../task.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? task;

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime? reminderAt;
  String priority = 'متوسطة';

  @override
  void initState() {
    super.initState();

    if (widget.task != null) {
      titleController.text = widget.task!.title;
      descriptionController.text = widget.task!.description;
      reminderAt = widget.task!.reminderAt;
      priority = widget.task!.priority;
    }
  }

  Future<void> pickReminder() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (date == null || !mounted) return;

    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null || !mounted) return;

    setState(() {
      reminderAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void saveTask() {
    String title = titleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('اكتب اسم المهمة أولًا')));
      return;
    }

    if (reminderAt == null || !reminderAt!.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('اختر موعدًا في المستقبل')));
      return;
    }

    Task task = Task(
      title: title,
      description: descriptionController.text.trim(),
      reminderAt: reminderAt!,
      priority: priority,
      isCompleted: widget.task?.isCompleted ?? false,
    );

    Navigator.pop(context, task);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'إضافة مهمة' : 'تعديل مهمة'),
        backgroundColor: Colors.blue.shade200,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(
              labelText: 'اسم المهمة',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'الوصف',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: Text(
              reminderAt == null
                  ? 'اختر التاريخ والوقت'
                  : '${reminderAt!.day}/${reminderAt!.month}/${reminderAt!.year} '
                        '${TimeOfDay.fromDateTime(reminderAt!).format(context)}',
            ),
            onTap: pickReminder,
          ),
          SizedBox(height: 15,),
          DropdownButton<String>(
            value: priority,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: 'منخفضة', child: Text('منخفضة')),
              DropdownMenuItem(value: 'متوسطة', child: Text('متوسطة')),
              DropdownMenuItem(value: 'عالية', child: Text('عالية')),
            ],
            onChanged: (value) {
              setState(() {
                priority = value!;
              });
            },
          ),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
              ),
              onPressed: saveTask,
              child: Text(widget.task == null ? 'حفظ المهمة' : 'حفظ التعديل'),
            ),
          ),
        ],
      ),
    );
  }
}
