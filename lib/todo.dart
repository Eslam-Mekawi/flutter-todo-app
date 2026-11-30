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
