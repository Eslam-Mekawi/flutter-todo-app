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

  test('the due date survives toJson and fromJson', () {
    final todo = Todo(title: 'Pay bill', dueDate: DateTime(2026, 12, 5));
    final copy = Todo.fromJson(todo.toJson());
    expect(copy.dueDate, DateTime(2026, 12, 5));
  });

  test('an old saved task without a due date still loads', () {
    final copy = Todo.fromJson({'title': 'Old task', 'done': false});
    expect(copy.dueDate, null);
  });

  test('a task with a past due date is overdue until it is done', () {
    final todo = Todo(title: 'Late', dueDate: DateTime(2020, 1, 1));
    expect(todo.isOverdue, true);
    todo.done = true;
    expect(todo.isOverdue, false);
  });

  test('sorting puts the nearest due date first', () {
    final tasks = [
      Todo(title: 'No date'),
      Todo(title: 'Later', dueDate: DateTime(2026, 12, 20)),
      Todo(title: 'Sooner', dueDate: DateTime(2026, 12, 5)),
    ];
    final sorted = sortedByDueDate(tasks);
    expect(sorted.map((t) => t.title).toList(), ['Sooner', 'Later', 'No date']);
  });

  test('sorting does not change the original list', () {
    final tasks = [
      Todo(title: 'No date'),
      Todo(title: 'Sooner', dueDate: DateTime(2026, 12, 5)),
    ];
    sortedByDueDate(tasks);
    expect(tasks.first.title, 'No date');
  });

  test('groupTodos puts every task in its day group', () {
    final now = DateTime(2026, 12, 3);
    final tasks = [
      Todo(title: 'Late', dueDate: DateTime(2026, 12, 1)),
      Todo(title: 'Today', dueDate: DateTime(2026, 12, 3)),
      Todo(title: 'Tomorrow', dueDate: DateTime(2026, 12, 4)),
      Todo(title: 'This week', dueDate: DateTime(2026, 12, 8)),
      Todo(title: 'Later', dueDate: DateTime(2026, 12, 25)),
      Todo(title: 'No date'),
    ];
    final groups = groupTodos(tasks, now);
    expect(groups.length, 6);
    expect(groups.first.label, 'Overdue');
    expect(groups.first.todos.first.title, 'Late');
    expect(groups.last.label, 'No date');
  });

  test('a finished task with an old date is not late', () {
    final now = DateTime(2026, 12, 3);
    final done = Todo(
      title: 'Finished',
      done: true,
      dueDate: DateTime(2026, 11, 20),
    );
    final groups = groupTodos([done], now);
    expect(groups.length, 1);
    expect(groups.first.label, 'Earlier');
  });

  test('empty groups are not returned', () {
    final now = DateTime(2026, 12, 3);
    final groups = groupTodos([Todo(title: 'No date')], now);
    expect(groups.length, 1);
    expect(groups.first.label, 'No date');
  });
}
