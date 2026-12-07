import 'package:material_ui/material_ui.dart';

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
    final card = Card(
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
        // Show the due date under the title. It is red when overdue.
        subtitle: todo.dueDate == null
            ? null
            : Text(
                'Due ${formatDate(todo.dueDate!)}',
                style: TextStyle(
                  color: todo.isOverdue ? Colors.red : Colors.grey,
                ),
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

    // TweenAnimationBuilder runs a small animation when the row first
    // appears: it fades in and slides up a little.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: child,
        ),
      ),
      child: card,
    );
  }
}
