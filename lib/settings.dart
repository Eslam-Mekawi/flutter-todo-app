import 'package:shared_preferences/shared_preferences.dart';

/// Saves small settings on the device, like the light or dark theme.
///
/// shared_preferences can remember true or false, so we use it for the
/// theme choice and read it again when the app starts.
class Settings {
  /// The name we use to find our true/false value inside shared_preferences.
  static const String _darkKey = 'darkMode';

  /// true when the app should use the dark theme.
  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkKey) ?? false;
  }

  /// Remembers the choice for the next time the app opens.
  Future<void> saveDarkMode(bool dark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkKey, dark);
  }
}
