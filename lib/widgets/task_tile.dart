import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  
  const TaskTile({super.key, required this.task});
  
  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(task.title),
      subtitle: task.description?.isNotEmpty == true 
          ? Text(task.description!) 
          : null,
    );
  }
}
