import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';
import '../constants/app_constants.dart';

class ThemeProvider extends ChangeNotifier {
  String _currentThemeName = 'Sage Calm';
  ThemeMode _themeMode = ThemeMode.light;
  Color? _accentColorOverride;
  String _fontStyle = 'Raleway & Lato';
  String _calendarStyle = 'Classic';
  String _widgetAppearance = 'Warm Ivory';

  String get currentThemeName => _currentThemeName;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  Color? get accentColorOverride => _accentColorOverride;
  Color get accentColor => _accentColorOverride ?? currentTheme.colorScheme.primary;
  String get fontStyle => _fontStyle;
  String get calendarStyle => _calendarStyle;
  String get widgetAppearance => _widgetAppearance;

  static const List<String> availableThemes = [
    'Midnight Forest',
    'Soft Earth',
    'Ocean Blue',
    'Sage Calm',
    'Lavender Haze',
    'Monochrome',
  ];

  static const Map<String, String> themeDescriptions = {
    'Midnight Forest': 'Charcoal, forest green, olive & silver',
    'Soft Earth': 'Ivory, beige, mocha & muted rose',
    'Ocean Blue': 'Navy, slate blue, ice blue & white',
    'Sage Calm': 'Sage, muted green, cream & stone',
    'Lavender Haze': 'Lavender, plum, soft grey & ivory',
    'Monochrome': 'Black, white, charcoal & grey',
  };

  static const Map<String, List<Color>> themePreviewColors = {
    'Midnight Forest': [Color(0xFF1B4332), Color(0xFF6B8E6B), Color(0xFFC5CDD1)],
    'Soft Earth': [Color(0xFF795548), Color(0xFFC4867B), Color(0xFFFAF5EE)],
    'Ocean Blue': [Color(0xFF1B3A5C), Color(0xFF5C82A6), Color(0xFFF3F7FA)],
    'Sage Calm': [Color(0xFF5B7B56), Color(0xFF7D9B76), Color(0xFFFAF7F2)],
    'Lavender Haze': [Color(0xFF6B4E71), Color(0xFFB39BC8), Color(0xFFF7F4FA)],
    'Monochrome': [Color(0xFF212121), Color(0xFF757575), Color(0xFFFAFAFA)],
  };

  ThemeData get currentTheme => AppTheme.buildNamedTheme(
        themeName: _currentThemeName,
        brightness: Brightness.light,
        accentOverride: _accentColorOverride,
        fontStyle: _fontStyle,
      );

  ThemeData get darkTheme => AppTheme.buildNamedTheme(
        themeName: _currentThemeName,
        brightness: Brightness.dark,
        accentOverride: _accentColorOverride,
        fontStyle: _fontStyle,
      );

  ThemeProvider() {
    loadFromPreferences();
  }

  Future<void> loadFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(AppConstants.prefThemeName);
    if (savedTheme != null && availableThemes.contains(savedTheme)) {
      _currentThemeName = savedTheme;
    }
    final modeIdx = prefs.getInt(AppConstants.prefThemeMode);
    if (modeIdx != null && modeIdx >= 0 && modeIdx < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[modeIdx];
    }
    final accentVal = prefs.getInt(AppConstants.prefAccentColor);
    if (accentVal != null) {
      _accentColorOverride = Color(accentVal);
    }
    _fontStyle = prefs.getString(AppConstants.prefFontStyle) ?? 'Raleway & Lato';
    _calendarStyle = prefs.getString(AppConstants.prefCalendarStyle) ?? 'Classic';
    _widgetAppearance = prefs.getString(AppConstants.prefWidgetAppearance) ?? 'Warm Ivory';
    notifyListeners();
  }

  Future<void> setTheme(String themeName) async {
    if (!availableThemes.contains(themeName)) return;
    _currentThemeName = themeName;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefThemeName, themeName);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefThemeMode, mode.index);
  }

  Future<void> toggleDarkMode() async {
    await setThemeMode(_themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }

  Future<void> setAccentColor(Color? color) async {
    _accentColorOverride = color;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (color == null) {
      await prefs.remove(AppConstants.prefAccentColor);
    } else {
      await prefs.setInt(AppConstants.prefAccentColor, color.value);
    }
  }

  Future<void> setFontStyle(String style) async {
    _fontStyle = style;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefFontStyle, style);
  }

  Future<void> setCalendarStyle(String style) async {
    _calendarStyle = style;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefCalendarStyle, style);
  }

  Future<void> setWidgetAppearance(String appearance) async {
    _widgetAppearance = appearance;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefWidgetAppearance, appearance);
  }
}
