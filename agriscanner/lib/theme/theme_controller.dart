import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  ThemeMode _themeMode;

  ThemeController({ThemeMode initialMode = ThemeMode.light}) : _themeMode = initialMode;

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  // Kaydedilmiş tema tercihini yükle
  static Future<ThemeMode> loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_themeKey) ?? false;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  // Tema tercihini kaydet
  Future<void> _saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }

  void setLight() {
    if (_themeMode == ThemeMode.light) return;
    _themeMode = ThemeMode.light;
    _saveTheme(false);
    notifyListeners();
  }

  void setDark() {
    if (_themeMode == ThemeMode.dark) return;
    _themeMode = ThemeMode.dark;
    _saveTheme(true);
    notifyListeners();
  }

  void toggle() {
    if (_themeMode == ThemeMode.dark) {
      setLight();
    } else {
      setDark();
    }
  }
}

class ThemeControllerProvider extends InheritedNotifier<ThemeController> {
  const ThemeControllerProvider({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<ThemeControllerProvider>();
    assert(provider != null, 'ThemeControllerProvider not found in widget tree');
    return provider!.notifier!;
  }
}
