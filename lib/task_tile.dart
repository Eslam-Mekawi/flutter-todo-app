import 'package:flutter/material.dart';

import 'todo.dart';

/// One row in the task list. It shows a card with a checkbox,
/// the task title and a delete button.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.titleMedium!;
    return Card(
      // Space around the card so the rows do not touch each other.
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        // The checkbox marks the task as done.
        leading: Checkbox(
          value: todo.done,
          onChanged: (_) => onToggle(),
        ),
        // AnimatedDefaultTextStyle changes the text style smoothly
        // (grey and crossed out) when the task is done.
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          style: textStyle.copyWith(
            decoration:
                todo.done ? TextDecoration.lineThrough : TextDecoration.none,
            color: todo.done ? Colors.grey : null,
          ),
          child: Text(todo.title),
        ),
        // Tap the task to edit it.
        onTap: onEdit,
        // The trash icon deletes the task.
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
