import 'package:material_ui/material_ui.dart';

import 'settings.dart';
import 'task_tile.dart';
import 'todo.dart';
import 'todo_storage.dart';

/// The app starts here. runApp() shows our first widget on the screen.
void main() => runApp(const TodoApp());

/// The root of the app. It sets the app title and the theme (colors),
/// and it remembers if the user chose the dark theme.
class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  /// Reads and saves the theme choice on the phone.
  final Settings _settings = Settings();

  /// true when the dark theme is on.
  bool _dark = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  /// Reads the saved choice when the app opens.
  Future<void> _loadTheme() async {
    final dark = await _settings.loadDarkMode();
    if (!mounted) return;
    setState(() => _dark = dark);
  }

  /// Switches between the light and the dark theme and saves the choice.
  Future<void> _toggleTheme() async {
    setState(() => _dark = !_dark);
    await _settings.saveDarkMode(_dark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      // The dark version of the same colors.
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      // MaterialApp picks theme or darkTheme from this value.
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: TodoPage(
        darkMode: _dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

/// Which tasks to show in the list.
enum TodoFilter { all, active, done }

/// The main screen. It is a StatefulWidget because the list of tasks
/// changes while the app runs (we add, edit, check and delete tasks).
class TodoPage extends StatefulWidget {
  const TodoPage({
    super.key,
    required this.darkMode,
    required this.onToggleTheme,
  });

  /// true when the dark theme is on. We use it to pick the button icon.
  final bool darkMode;

  /// Called when the user taps the theme button.
  final VoidCallback onToggleTheme;

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  /// Handles saving and loading tasks on the phone.
  final _storage = TodoStorage();

  /// The tasks shown on the screen.
  final List<Todo> _todos = [];

  /// The filter chosen with the buttons above the list.
  TodoFilter _filter = TodoFilter.all;

  /// The text typed in the search box. An empty text means "show all".
  String _search = '';

  /// Lets us read and clear the search box.
  final TextEditingController _searchController = TextEditingController();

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

  @override
  void dispose() {
    // Free the search box when the screen is closed.
    _searchController.dispose();
    super.dispose();
  }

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

  /// The tasks whose title contains the search text.
  /// When the search box is empty we return the list as it is.
  List<Todo> _searchIn(List<Todo> list) {
    final text = _search.trim().toLowerCase();
    if (text.isEmpty) return list;
    return list.where((t) => t.title.toLowerCase().contains(text)).toList();
  }

  /// The tasks that match the current filter and the search text,
  /// sorted by due date.
  List<Todo> get _visible {
    switch (_filter) {
      case TodoFilter.active:
        return sortedByDueDate(_searchIn(_todos.where((t) => !t.done).toList()));
      case TodoFilter.done:
        return sortedByDueDate(_searchIn(_todos.where((t) => t.done).toList()));
      case TodoFilter.all:
        return sortedByDueDate(_searchIn(_todos));
    }
  }

  /// Removes every finished task. The Undo button puts them all back.
  Future<void> _clearDone() async {
    final removed = _todos.where((t) => t.done).toList();
    if (removed.isEmpty) return;
    setState(() => _todos.removeWhere((t) => t.done));
    await _save();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Cleared ${removed.length} finished tasks'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              setState(() => _todos.addAll(removed));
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

  /// One task row, with the swipe to delete it.
  Widget _buildTile(Todo todo) {
    // The place of this task in the full list (the list may be filtered).
    final realIndex = _todos.indexOf(todo);
    // Dismissible lets the user swipe a task to the left to delete it.
    return Dismissible(
      key: ObjectKey(todo),
      direction: DismissDirection.endToStart,
      // The red area that appears behind the task while swiping.
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _delete(realIndex),
      child: TaskTile(
        todo: todo,
        onToggle: () => _toggle(realIndex),
        onEdit: () => _showEditor(index: realIndex),
        onDelete: () => _delete(realIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        centerTitle: true,
        actions: [
          // Shown only when there is a finished task to remove.
          if (_todos.any((t) => t.done))
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Clear finished tasks',
              onPressed: _clearDone,
            ),
          // One tap switches between the light and the dark theme.
          IconButton(
            icon: Icon(widget.darkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: widget.darkMode ? 'Light theme' : 'Dark theme',
            onPressed: widget.onToggleTheme,
          ),
        ],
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
      body: Column(
        children: [
          // Three buttons: show all tasks, only open tasks, or only done tasks.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SegmentedButton<TodoFilter>(
              segments: const [
                ButtonSegment(value: TodoFilter.all, label: Text('All')),
                ButtonSegment(value: TodoFilter.active, label: Text('Not done')),
                ButtonSegment(value: TodoFilter.done, label: Text('Done')),
              ],
              selected: {_filter},
              onSelectionChanged: (selection) =>
                  setState(() => _filter = selection.first),
            ),
          ),
          // A small box to find a task by its title.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _search = value),
              decoration: InputDecoration(
                hintText: 'Search tasks',
                isDense: true,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: visible.isEmpty
                  ? _EmptyState(
                      key: ValueKey('empty-$_filter'),
                      message: _todos.isEmpty
                          ? 'No tasks yet. Tap + to add one.'
                          : _search.trim().isEmpty
                              ? 'No tasks in this filter.'
                              : 'No tasks match your search.',
                    )
                  : ListView(
                      key: const ValueKey('list'),
                      padding: const EdgeInsets.only(bottom: 90),
                      children: [
                        for (final group
                            in groupTodos(visible, DateTime.now())) ...[
                          _GroupHeader(
                            label: group.label,
                            count: group.todos.length,
                          ),
                          for (final todo in group.todos) _buildTile(todo),
                        ],
                      ],
                    ),
            ),
          ),
        ],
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

/// Friendly message shown when there is nothing to list.
class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key, required this.message});

  /// The text under the icon.
  final String message;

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
          Text(message),
        ],
      ),
    );
  }
}

/// The small title above a group of tasks, for example "Today (2)".
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label, required this.count});

  /// The name of the group.
  final String label;

  /// How many tasks are in the group.
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
      child: Text(
        '$label ($count)',
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
