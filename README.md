# flutter-todo-app

A simple To-Do app built with Flutter and Dart.

## Features

- Add, edit and delete tasks
- Mark tasks as done (the text fades to grey and gets a line through it)
- Swipe a task to the left to delete it, with an Undo button
- A progress bar at the top shows how many tasks are done
- Small animations: rows fade in, the empty screen fades in and out
- Optional due date for each task (red when overdue)
- Filter buttons: All, Not done, Done
- A search box to find a task by its title
- One button removes all the finished tasks at once, with Undo
- Tasks are grouped by day (Overdue, Today, Tomorrow, This week, Later) under small titles
- Tasks are sorted by due date (the nearest date first, tasks without a date at the end)
- Tasks are saved on the device (shared_preferences)

## Run it

1. Install Flutter: https://docs.flutter.dev/get-started/install
2. In this folder, run `flutter create .` once to generate the platform folders (android, ios, and so on). It keeps the existing `lib/main.dart` and `pubspec.yaml`.
3. Run `flutter pub get`
4. Run `flutter run`

## Project layout

- `lib/main.dart`: the screen and app entry point
- `lib/task_tile.dart`: one task row (card, checkbox, animations)
- `lib/todo.dart`: the Todo model (title, done, due date)
- `lib/todo_storage.dart`: saving and loading tasks on the device
- `test/todo_test.dart`: unit tests for the model

## Status

Practice project, work in progress. Next ideas: a reminder when a task is due, and a small calendar view.
