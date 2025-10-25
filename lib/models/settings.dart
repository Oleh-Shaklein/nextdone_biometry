import 'package:flutter/material.dart';

enum AppTheme { light, dark }
enum AppLocale { en, uk }

class Settings extends ChangeNotifier {
  AppTheme theme;
  AppLocale locale;

  Settings({
    this.theme = AppTheme.light,
    this.locale = AppLocale.uk,
  });

  void setTheme(AppTheme value) {
    theme = value;
    notifyListeners();
  }

  void setLocale(AppLocale value) {
    locale = value;
    notifyListeners();
  }
}