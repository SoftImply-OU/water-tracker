import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import 'app_theme.dart';

class ThemeModeNotifier extends ChangeNotifier {
  static const String _boxName = 'settings';
  static const String _key = 'theme_is_black';

  bool _isBlack = false;

  ThemeModeNotifier() {
    _load();
  }

  bool get isBlack => _isBlack;

  ThemeData get currentTheme => _isBlack ? AppTheme.black : AppTheme.dark;

  void _load() {
    final box = Hive.box(_boxName);
    _isBlack = box.get(_key, defaultValue: false) as bool;
  }

  Future<void> toggleTheme() async {
    _isBlack = !_isBlack;
    final box = Hive.box(_boxName);
    await box.put(_key, _isBlack);
    notifyListeners();
  }

  Future<void> setBlack({required bool value}) async {
    if (_isBlack == value) return;
    _isBlack = value;
    final box = Hive.box(_boxName);
    await box.put(_key, _isBlack);
    notifyListeners();
  }
}
