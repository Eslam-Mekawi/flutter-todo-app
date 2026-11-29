import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/todo.dart';

// Unit tests for the Todo model. Run them with: flutter test
void main() {
  test('a new task is not done', () {
    final todo = Todo(title: 'Study Dart');
    expect(todo.done, false);
  });

  test('a task survives toJson and fromJson', () {
    // Save the task to a Map, then rebuild it. It must stay the same.
    final todo = Todo(title: 'Build the To-Do app', done: true);
    final copy = Todo.fromJson(todo.toJson());
    expect(copy.title, 'Build the To-Do app');
    expect(copy.done, true);
  });
}
