import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo/models/task.dart';
import 'package:flutter_todo/services/task_services.dart';

void main() {
  test('add and getAllTasks returns unmodifiable list', () {
    final service = TaskService();
    final t = Task(title: 'T');
    service.addTask(t);
    final list = service.getAllTasks();
    expect(list.length, 1);
    expect(() => list.add(Task(title: 'x')), throwsA(isA<UnsupportedError>()));
  });

  test('remove and update behavior', () {
    final service = TaskService();
    final t1 = Task(title: 'A');
    final t2 = Task(title: 'B');
    service.addTask(t1);
    final removed = service.removeTask(t1);
    expect(removed, true);
    service.addTask(t1);
    service.updateTask(t1, t2);
    final list = service.getAllTasks();
    expect(list.first, equals(t2));
  });

  test('update throws when task not found', () {
    final service = TaskService();
    final missing = Task(title: 'No');
    expect(() => service.updateTask(missing, Task(title: 'X')), throwsArgumentError);
  });
}
