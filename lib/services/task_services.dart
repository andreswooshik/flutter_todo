import '../models/task.dart';

abstract class ITaskService {
  List<Task> getAllTasks();
  void addTask(Task task);
  bool removeTask(Task task);
  void updateTask(Task oldTask, Task newTask);
}

class TaskService implements ITaskService {
  final List<Task> _tasks = [];

  @override
  List<Task> getAllTasks() => List.unmodifiable(_tasks);

  @override
  void addTask(Task task) => _tasks.add(task);

  @override
  bool removeTask(Task task) => _tasks.remove(task);

  @override
  void updateTask(Task oldTask, Task newTask) {
    final index = _tasks.indexOf(oldTask);
    if (index == -1) {
      throw ArgumentError('Task to update not found');
    }
    _tasks[index] = newTask;
  }
}
