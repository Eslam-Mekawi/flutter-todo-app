import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'todo.dart';

/// Saves and loads the to-do list on the phone.
///
/// We use the shared_preferences package. It stores small pieces of data
/// (like text) on the device, so the tasks are still there after the app
/// is closed and opened again.
class TodoStorage {
  /// The name (key) under which the whole list is saved.
  static const _storageKey = 'todos';

  /// Reads the saved list. Returns an empty list if nothing was saved yet.
  Future<List<Todo>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return [];

    // The list was saved as JSON text, so we decode it and rebuild each Todo.
    return (jsonDecode(raw) as List)
        .map((e) => Todo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Saves the whole list as one JSON text.
  Future<void> save(List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(todos.map((t) => t.toJson()).toList()),
    );
  }
}
