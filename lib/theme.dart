import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  bool _dark = false;
  bool get isDark => _dark;
  ThemeMode get mode => _dark ? ThemeMode.dark : ThemeMode.light;

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    _dark = prefs.getBool(_key) ?? false;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    if (_dark == value) return;
    _dark = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
    notifyListeners();
  }

  static const _key = 'app_dark_mode';
}

final themeController = ThemeController();

class AppRestartController extends ChangeNotifier {
  int _generation = 0;
  int get generation => _generation;
  VoidCallback? _restartCallback;

  void configure(VoidCallback callback) {
    _restartCallback = callback;
  }

  void restart() {
    _generation++;
    notifyListeners();
    _restartCallback?.call();
  }
}

final appRestartController = AppRestartController();
