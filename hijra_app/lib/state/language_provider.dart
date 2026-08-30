import 'package:flutter/material.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _language = const Locale('en');

  Locale get language => _language;

  void setLanguage(Locale language) {
    if (language == _language) {
      return;
    }
    _language = language;
    notifyListeners();
  }
}
