import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  LanguageProvider(
    this._prefs,
  ); // Constructor that takes SharedPreferencesAsync as a parameter
  final SharedPreferencesAsync
  _prefs; // Store the SharedPreferencesAsync instance for later use
  static const _key = 'language'; // Key used to store the selected language in shared preferences

  Locale _language = const Locale('en'); // Default language is English

  Locale get language => _language; // Getter for the current language

  Future<void> load() async {
    // Load the saved language from shared preferences
    final stored = await _prefs.getString(
      _key,
    ); // Retrieve the stored language as a string
    _language = stored == null ? const Locale('en') : Locale(stored); // Convert the stored string back to a Locale, defaulting to English if not found
    notifyListeners(); // Notify listeners that the language has changed
  }

  Future<void> setLanguage(Locale language) async {
    if (language == _language) {
      return; // If the new language is the same as the current one, do nothing
    }
    _language = language; // Update the current language
    notifyListeners(); // Notify listeners that the language has changed
    await _prefs.setString(
      _key,
      language.languageCode,
    ); // Save the new language to shared preferences as a string
  }
}
