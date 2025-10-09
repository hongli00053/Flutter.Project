import 'package:flutter/material.dart';

class LocalizationNotifier extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  void setLocalization(Locale locale) {
    _locale = locale;
    notifyListeners();
  }
}
