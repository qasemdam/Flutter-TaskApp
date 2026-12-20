class Task {
  int? id;
  final String title;
  final String description;
  final DateTime reminderAt;
  final String priority;
  bool isCompleted;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.reminderAt,
    required this.priority,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'reminderAt': reminderAt.toIso8601String(),
      'priority': priority,
      'isCompleted': isCompleted,
    };
  }

  factory Task.fromMap(int id, Map<String, dynamic> data) {
    return Task(
      id: id,
      title: data['title'],
      description: data['description'],
      reminderAt: DateTime.parse(data['reminderAt']),
      priority: data['priority'],
      isCompleted: data['isCompleted'],
    );
  }
}