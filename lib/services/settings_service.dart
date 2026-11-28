import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  bool _isDark = true;
  bool _speechEnabled = true;

  bool get isDark => _isDark;
  bool get speechEnabled => _speechEnabled;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('is_dark') ?? true;
    _speechEnabled = prefs.getBool('speech_enabled') ?? true;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    _isDark = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark', value);
  }

  Future<void> setSpeechEnabled(bool value) async {
    _speechEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('speech_enabled', value);
  }
}
