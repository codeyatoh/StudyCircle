import 'package:flutter/material.dart';

enum TaskPriority { low, medium, high }

enum TaskStatus { pending, inProgress, completed }

class TaskModel {
  TaskModel({
    required this.id,
    required this.title,
    required this.subject,
    this.dueDate,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String subject;
  final DateTime? dueDate;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;

  TaskModel copyWith({
    String? title,
    String? subject,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? completedAt,
  }) {
    return TaskModel(
      id: id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

class TasksController extends ChangeNotifier {
  TasksController() {
    _tasks = _mockTasks();
  }

  List<TaskModel> _tasks = [];

  List<TaskModel> get tasks => _tasks;

  void addTask({
    required String title,
    required String subject,
    DateTime? dueDate,
    TaskPriority priority = TaskPriority.medium,
  }) {
    final task = TaskModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      subject: subject,
      dueDate: dueDate,
      priority: priority,
      createdAt: DateTime.now(),
    );
    _tasks = [task, ..._tasks];
    notifyListeners();
  }

  void updateTask(
    String id, {
    String? title,
    String? subject,
    DateTime? dueDate,
  }) {
    _tasks = _tasks
        .map(
          (task) => task.id == id
              ? task.copyWith(title: title, subject: subject, dueDate: dueDate)
              : task,
        )
        .toList();
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks = _tasks.where((task) => task.id != id).toList();
    notifyListeners();
  }

  void toggleTaskStatus(String id) {
    _tasks = _tasks.map((task) {
      if (task.id != id) return task;
      final newStatus = task.status == TaskStatus.completed
          ? TaskStatus.pending
          : TaskStatus.completed;
      return task.copyWith(
        status: newStatus,
        completedAt: newStatus == TaskStatus.completed ? DateTime.now() : null,
      );
    }).toList();
    notifyListeners();
  }

  List<TaskModel> getTasksByFilter(String filter) {
    final today = DateTime.now();
    switch (filter) {
      case 'today':
        return _tasks.where((task) {
          if (task.status == TaskStatus.completed || task.dueDate == null)
            return false;
          return task.dueDate!.year == today.year &&
              task.dueDate!.month == today.month &&
              task.dueDate!.day == today.day;
        }).toList();
      case 'week':
        final weekAhead = today.add(const Duration(days: 7));
        return _tasks.where((task) {
          if (task.status == TaskStatus.completed || task.dueDate == null)
            return false;
          return task.dueDate!.isAfter(
                today.subtract(const Duration(days: 1)),
              ) &&
              task.dueDate!.isBefore(weekAhead);
        }).toList();
      case 'completed':
        return _tasks
            .where((task) => task.status == TaskStatus.completed)
            .toList();
      case 'all':
      default:
        return _tasks
            .where((task) => task.status != TaskStatus.completed)
            .toList();
    }
  }

  List<TaskModel> _mockTasks() {
    return [
      TaskModel(
        id: '1',
        title: 'Review Chapter 5',
        subject: 'Biology',
        dueDate: DateTime.now(),
        priority: TaskPriority.high,
        status: TaskStatus.pending,
        createdAt: DateTime.now(),
      ),
      TaskModel(
        id: '2',
        title: 'Finish math quiz review',
        subject: 'Mathematics',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: TaskPriority.medium,
        status: TaskStatus.pending,
        createdAt: DateTime.now(),
      ),
      TaskModel(
        id: '3',
        title: 'Read Chapter 3',
        subject: 'History',
        priority: TaskPriority.low,
        status: TaskStatus.pending,
        createdAt: DateTime.now(),
      ),
      TaskModel(
        id: '4',
        title: 'Complete lab report',
        subject: 'Chemistry',
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        priority: TaskPriority.high,
        status: TaskStatus.completed,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        completedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}

class TasksProvider extends InheritedNotifier<TasksController> {
  const TasksProvider({
    super.key,
    required TasksController controller,
    required Widget child,
  }) : super(notifier: controller, child: child);

  static TasksController of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<TasksProvider>();
    assert(provider != null, 'TasksProvider not found');
    return provider!.notifier!;
  }

  @override
  bool updateShouldNotify(covariant InheritedNotifier<TasksController> old) {
    return notifier != old.notifier;
  }
}
