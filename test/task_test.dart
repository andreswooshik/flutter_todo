import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo/models/task.dart';

void main() {
  test('Task equality, copyWith and map conversion', () {
    final t1 = Task(title: 'Buy milk', description: '2 liters');
    final t2 = Task(title: 'Buy milk', description: '2 liters');
    expect(t1, equals(t2));

    final t3 = t1.copyWith(description: '3 liters');
    expect(t3.title, 'Buy milk');
    expect(t3.description, '3 liters');

    final map = t3.toMap();
    final t4 = Task.fromMap(map);
    expect(t4, equals(t3));
  });
}
