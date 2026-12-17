import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout.dart';

/// The only class that knows the data is kept in shared_preferences.
class StorageService {
  static const _sessionsKey = 'sessions';
  static const _templatesKey = 'templates';
  static const _themeKey = 'theme';

  /// Throws if the saved data cannot be read.
  Future<List<WorkoutSession>> loadSessions() async {
    final list = await _loadList(_sessionsKey);
    return [for (final item in list) WorkoutSession.fromJson(item)];
  }

  /// Throws if the saved data cannot be read.
  Future<List<WorkoutTemplate>> loadTemplates() async {
    final list = await _loadList(_templatesKey);
    return [for (final item in list) WorkoutTemplate.fromJson(item)];
  }

  Future<bool> saveSessions(List<WorkoutSession> sessions) =>
      _save(_sessionsKey, sessions);

  Future<bool> saveTemplates(List<WorkoutTemplate> templates) =>
      _save(_templatesKey, templates);

  Future<String?> loadTheme() async =>
      (await SharedPreferences.getInstance()).getString(_themeKey);

  Future<void> saveTheme(String theme) async =>
      (await SharedPreferences.getInstance()).setString(_themeKey, theme);

  Future<List> _loadList(String key) async {
    final text = (await SharedPreferences.getInstance()).getString(key);
    return text == null ? [] : jsonDecode(text) as List;
  }

  Future<bool> _save(String key, List items) async =>
      (await SharedPreferences.getInstance()).setString(key, jsonEncode(items));
}
