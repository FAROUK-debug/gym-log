import 'package:material_ui/material_ui.dart';

import '../services/storage_service.dart';

/// Holds the theme.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage);

  final StorageService _storage;

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    _themeMode =
        ThemeMode.values.asNameMap()[await _storage.loadTheme()] ??
        ThemeMode.system;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveTheme(mode.name);
  }
}
