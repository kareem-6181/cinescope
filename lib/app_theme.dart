import 'package:flutter/material.dart';

class AppSettingsTheme extends ChangeNotifier {
  AppSettingsTheme._();

  static final AppSettingsTheme instance = AppSettingsTheme._();

  ThemeMode _themeMode = ThemeMode.dark;

  ThemeMode get currentThemeMode => _themeMode;

  static ThemeMode get themeMode => instance._themeMode;

  static set themeMode(ThemeMode mode) {
    instance.setThemeMode(mode);
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;

    _themeMode = mode;
    notifyListeners();
  }

  void toggleTheme() {
    setThemeMode(
      _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark,
    );
  }
}

class AppTheme {
  static const Color primaryColor = Color(0xFFE5A12A);
  static const Color darkBackground = Color(0xFF090B10);
  static const Color darkSurface = Color(0xFF151922);
  static const Color lightBackground = Color(0xFFF5F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBackground,
    primaryColor: primaryColor,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      surface: darkSurface,
      onSurface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: darkBackground,
      elevation: 0,
      centerTitle: false,
    ),
    cardColor: darkSurface,
    useMaterial3: true,
  );

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: lightBackground,
    primaryColor: primaryColor,
    colorScheme: const ColorScheme.light(
      primary: primaryColor,
      surface: lightSurface,
      onSurface: Color(0xFF171923),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: lightBackground,
      elevation: 0,
      centerTitle: false,
    ),
    cardColor: lightSurface,
    useMaterial3: true,
  );
}