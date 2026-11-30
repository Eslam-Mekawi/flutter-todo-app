import 'package:flutter/material.dart';

import 'task_tile.dart';
import 'todo.dart';
import 'todo_storage.dart';

/// The app starts here. runApp() shows our first widget on the screen.
void main() => runApp(const TodoApp());

/// The root of the app. It sets the app title and the theme (colors).
class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const TodoPage(),
    );
  }
}

/// The main screen. It is a StatefulWidget because the list of tasks
/// changes while the app runs (we add, edit, check and delete tasks).
class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  /// Handles saving and loading tasks on the phone.
  final _storage = TodoStorage();

  /// The tasks shown on the screen.
  final List<Todo> _todos = [];

  @override
  void initState() {
    super.initState();
    // When the screen opens, load the tasks that were saved before.
    _load();
  }

  /// Loads saved tasks and shows them.
  Future<void> _load() async {
    final saved = await _storage.load();
    // If the screen was closed while loading, do nothing.
    if (!mounted) return;
    // setState tells Flutter to redraw the screen with the new data.
    setState(() => _todos.addAll(saved));
  }

  /// Saves the current list. We call this after every change.
  Future<void> _save() => _storage.save(_todos);

  /// Shows a dialog to add a new task, or to edit one when [index] is given.
  Future<void> _showEditor({int? index}) async {
    // The text box starts empty for a new task, or with the old title for edit.
    final controller = TextEditingController(
      text: index == null ? '' : _todos[index].title,
    );
    // The due date picked in the dialog. null means no due date.
    DateTime? dueDate = index == null ? null : _todos[index].dueDate;

    // showDialog waits until the user closes the dialog and returns the text.
    final result = await showDialog<String>(
      context: context,
      // StatefulBuilder lets the dialog redraw itself when a date is picked.
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final current = dueDate;
          return AlertDialog(
            title: Text(index == null ? 'New task' : 'Edit task'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration:
                      const InputDecoration(hintText: 'What needs to be done?'),
                  onSubmitted: (value) => Navigator.of(context).pop(value),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        current == null
                            ? 'No due date'
                            : 'Due: ${formatDate(current)}',
                      ),
                    ),
                    // Opens the built-in date picker.
                    IconButton(
                      icon: const Icon(Icons.event),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: current ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setDialogState(() => dueDate = picked);
                        }
                      },
                    ),
                    // Removes the due date again.
                    if (current != null)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setDialogState(() => dueDate = null),
                      ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(controller.text),
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );

    // Ignore empty text or a cancelled dialog.
    final title = result?.trim() ?? '';
    if (title.isEmpty) return;

    setState(() {
      if (index == null) {
        _todos.add(Todo(title: title, dueDate: dueDate)); // add a new task
      } else {
        _todos[index].title = title; // change the old task
        _todos[index].dueDate = dueDate; // change the due date
      }
    });
    await _save();
  }

  /// Marks a task as done, or not done.
  Future<void> _toggle(int index) async {
    setState(() => _todos[index].done = !_todos[index].done);
    await _save();
  }

  /// Deletes a task.
  Future<void> _delete(int index) async {
    // Keep the task so we can put it back if the user taps Undo.
    final removed = _todos[index];
    setState(() => _todos.removeAt(index));
    await _save();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${removed.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              // Put the task back in its old place (or at the end).
              final at = index > _todos.length ? _todos.length : index;
              setState(() => _todos.insert(at, removed));
              await _save();
            },
          ),
        ),
      );
  }

  /// How much of the list is done, from 0.0 to 1.0.
  double get _progress => _todos.isEmpty
      ? 0
      : _todos.where((t) => t.done).length / _todos.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        centerTitle: true,
        // A thin bar under the title that shows how many tasks are done.
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: _progress),
            duration: const Duration(milliseconds: 400),
            builder: (context, value, _) =>
                LinearProgressIndicator(value: value),
          ),
        ),
      ),
      // AnimatedSwitcher fades between the empty message and the list.
      // Each child needs a different key so Flutter knows it changed.
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _todos.isEmpty
            ? const _EmptyState(key: ValueKey('empty'))
            : ListView.builder(
              key: const ValueKey('list'),
              itemCount: _todos.length,
              itemBuilder: (context, index) {
                final todo = _todos[index];
                // Dismissible lets the user swipe a task to the left to delete it.
                return Dismissible(
                  key: ObjectKey(todo),
                  direction: DismissDirection.endToStart,
                  // The red area that appears behind the task while swiping.
                  background: Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    padding: const EdgeInsets.only(right: 24),
                    alignment: Alignment.centerRight,
                    decoration: BoxDecoration(
                      color: Colors.red.shade400,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => _delete(index),
                  child: TaskTile(
                    todo: todo,
                    onToggle: () => _toggle(index),
                    onEdit: () => _showEditor(index: index),
                    onDelete: () => _delete(index),
                  ),
                );
              },
            ),
      ),
      // The + button opens the dialog to add a new task.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
    );
  }
}

/// Friendly message shown when there are no tasks yet.
class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.checklist,
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          const Text('No tasks yet. Tap + to add one.'),
        ],
      ),
    );
  }
}
