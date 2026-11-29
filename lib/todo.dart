/// The Todo model: one task in the list.
///
/// A model is just a small class that describes the data of the app.
/// Here, a task has a title (the text) and a done flag (true or false).
class Todo {
  Todo({required this.title, this.done = false});

  /// The text of the task, for example "Study Dart".
  String title;

  /// true when the task is finished. A new task starts as not done.
  bool done;

  /// Turns the task into a Map so it can be saved as text (JSON).
  Map<String, dynamic> toJson() => {'title': title, 'done': done};

  /// Builds a task back from a Map that was loaded from saved text.
  factory Todo.fromJson(Map<String, dynamic> json) =>
      Todo(title: json['title'] as String, done: json['done'] as bool);
}
