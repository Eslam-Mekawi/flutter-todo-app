/// The Todo model: one task in the list.
///
/// A model is just a small class that describes the data of the app.
/// Here, a task has a title (the text), a done flag (true or false)
/// and an optional due date.
class Todo {
  Todo({required this.title, this.done = false, this.dueDate});

  /// The text of the task, for example "Study Dart".
  String title;

  /// true when the task is finished. A new task starts as not done.
  bool done;

  /// The day the task should be finished. null means no due date.
  DateTime? dueDate;

  /// true when the due date is before today and the task is not done.
  bool get isOverdue {
    final due = dueDate;
    if (due == null || done) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return due.isBefore(today);
  }

  /// Turns the task into a Map so it can be saved as text (JSON).
  /// The date is saved as text too (for example "2026-12-05T00:00:00.000").
  Map<String, dynamic> toJson() => {
        'title': title,
        'done': done,
        'dueDate': dueDate?.toIso8601String(),
      };

  /// Builds a task back from a Map that was loaded from saved text.
  /// Old saved tasks have no dueDate, so we treat a missing date as null.
  factory Todo.fromJson(Map<String, dynamic> json) {
    final rawDate = json['dueDate'] as String?;
    return Todo(
      title: json['title'] as String,
      done: json['done'] as bool,
      dueDate: rawDate == null ? null : DateTime.parse(rawDate),
    );
  }
}

/// Writes a date as year-month-day, for example 2026-12-05.
String formatDate(DateTime d) {
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$day';
}

/// Puts the tasks in the order we show them in the list:
/// tasks with a due date first (the nearest date first),
/// and tasks without a date at the end.
List<Todo> sortedByDueDate(List<Todo> todos) {
  final list = List<Todo>.of(todos);
  list.sort((a, b) {
    final dateA = a.dueDate;
    final dateB = b.dueDate;
    if (dateA == null && dateB == null) return 0;
    if (dateA == null) return 1; // no date: goes after the others
    if (dateB == null) return -1;
    return dateA.compareTo(dateB); // the nearest date first
  });
  return list;
}

/// One group of tasks that we show under the same small title.
class TodoGroup {
  TodoGroup({required this.label, required this.todos});

  /// The title above the group, for example "Today".
  final String label;

  /// The tasks in this group.
  final List<Todo> todos;
}

/// Splits the tasks into day groups: Overdue, Today, Tomorrow, This week,
/// Later, Earlier (finished tasks with an old date) and No date.
/// Empty groups are not returned, so the list only shows what has tasks.
List<TodoGroup> groupTodos(List<Todo> todos, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final groups = <String, List<Todo>>{
    'Overdue': <Todo>[],
    'Today': <Todo>[],
    'Tomorrow': <Todo>[],
    'This week': <Todo>[],
    'Later': <Todo>[],
    'Earlier': <Todo>[],
    'No date': <Todo>[],
  };

  for (final todo in todos) {
    final due = todo.dueDate;
    if (due == null) {
      groups['No date']!.add(todo);
      continue;
    }
    final day = DateTime(due.year, due.month, due.day);
    final days = day.difference(today).inDays;
    if (days < 0) {
      // A finished task is not late, so it goes to "Earlier".
      groups[todo.done ? 'Earlier' : 'Overdue']!.add(todo);
    } else if (days == 0) {
      groups['Today']!.add(todo);
    } else if (days == 1) {
      groups['Tomorrow']!.add(todo);
    } else if (days <= 7) {
      groups['This week']!.add(todo);
    } else {
      groups['Later']!.add(todo);
    }
  }

  final result = <TodoGroup>[];
  for (final entry in groups.entries) {
    if (entry.value.isEmpty) continue;
    result.add(TodoGroup(label: entry.key, todos: entry.value));
  }
  return result;
}
