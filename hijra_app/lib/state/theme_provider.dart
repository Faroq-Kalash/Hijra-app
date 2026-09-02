import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(
    this._prefs,
  ); // Constructor that takes SharedPreferencesAsync as a parameter
  final SharedPreferencesAsync
  _prefs; // Store the SharedPreferencesAsync instance for later use
  static const _key = 'themeMode'; // Key used to store the selected theme mode in shared preferences
  ThemeMode _themeMode = ThemeMode.system; // Default theme mode is system
  ThemeMode get themeMode => _themeMode; // Getter for the current theme mode

  Future<void> load() async {
    // Load the saved theme mode from shared preferences
    final stored = await _prefs.getString(
      _key,
    ); // Retrieve the stored theme mode as a string
    _themeMode = ThemeMode.values.asNameMap()[stored] ?? ThemeMode.system; // Convert the stored string back to a ThemeMode enum value, defaulting to system if not found
    notifyListeners(); // Notify listeners that the theme mode has changed
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    // Set the theme mode and save it to shared preferences
    if (themeMode == _themeMode) return; // If the new theme mode is the same as the current one, do nothing
    _themeMode = themeMode; // Update the current theme mode
    notifyListeners(); // Notify listeners that the theme mode has changed
    await _prefs.setString(
      _key,
      themeMode.name,
    ); // Save the new theme mode to shared preferences as a string
  }
}
