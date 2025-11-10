// controllers/theme_controller.dart

import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  static const String _key = 'isDarkMode';
  RxBool isDarkMode = false.obs; // Default to dark mode

  // --- REDCONNECT DARK THEME (Unchanged) ---
  static ThemeData darkTheme = ThemeData(
    scaffoldBackgroundColor: const Color(0xFF0B1E24),
    primaryColor: const Color(0xFF4DB6AC),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0B1E24),
      foregroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    fontFamily: 'Gotham Black',
    brightness: Brightness.dark,
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF4DB6AC),
      foregroundColor: Colors.white,
    ),
    iconTheme: const IconThemeData(color: Colors.white70),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF112D34),
      selectedItemColor: Color(0xFF4DB6AC),
      unselectedItemColor: Colors.white54,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
      labelLarge: TextStyle(color: Colors.white),
    ),
  );

  // --- REDCONNECT LIGHT THEME (Red + White + Gray) ---
  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: const Color(0xFFFDFDFD), // clean white
    primaryColor: const Color.fromARGB(255, 249, 44, 44), // bold medical red
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFFDFDFD),
      foregroundColor: Color(0xFFB71C1C),
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFFB71C1C)),
      titleTextStyle: TextStyle(
        color: Color(0xFFB71C1C),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    fontFamily: 'Gotham Black',
    brightness: Brightness.light,
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFFB71C1C),
      foregroundColor: Colors.white,
    ),
    iconTheme: const IconThemeData(color: Color(0xFFB71C1C)),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: Color(0xFFB71C1C),
      unselectedItemColor: Color(0xFF888888),
      elevation: 1,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFF1A1A1A)),
      bodyMedium: TextStyle(color: Color(0xFF444444)),
      labelLarge: TextStyle(color: Color(0xFFB71C1C)),
    ),
    cardColor: Colors.white,
    colorScheme: ColorScheme.light(
      primary: const Color(0xFFB71C1C),
      secondary: const Color(0xFFD32F2F),
      surface: Colors.white,
      background: const Color(0xFFFDFDFD),
      error: const Color(0xFFD32F2F),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: const Color(0xFF1A1A1A),
      onBackground: const Color(0xFF1A1A1A),
      onError: Colors.white,
      brightness: Brightness.light,
    ),
  );

  // --- Color Maps ---

  static final Map<String, dynamic> lightThemeColors = {
    'primaryColor': const Color.fromARGB(255, 245, 69, 69), // strong red
    'secondaryColor': const Color(0xFFFFEBEE), // light rose for cards
    'tertiaryColor': const Color(0xFFFFCDD2), // soft blush accent
    'onPrimary': Colors.white,
    'onSecondary': const Color(0xFFB71C1C),
    'textColor': const Color(0xFF1A1A1A),
    'subTextColor': const Color(0xFF555555),
    'backgroundColor': const Color(0xFFFDFDFD),
    'onBackgroundContainer': Colors.white,
    'backgroundContainer': const Color(0xFFFFF5F5),
    'oppositeColor': const Color(0xFF0B1E24),
    'fillColor': const Color(0xFFFFEBEE),
    'errorColor': const Color(0xFFD32F2F),
    'primaryTextColor': const Color(0xFFB71C1C),
    'accentColor': const Color(0xFFD32F2F),
    'scaffoldBackgroundColor': const Color(0xFFFDFDFD),
    'fabColor': const Color(0xFFB71C1C),
    'iconColor': const Color(0xFFB71C1C),
    'bottomNavBarColor': Colors.white,
    'bottomNavBarSelectedItemColor': const Color(0xFFB71C1C),
    'bottomNavBarUnselectedItemColor': const Color(0xFF888888),
  };

  static final Map<String, dynamic> darkThemeColors = {
    'primaryColor': const Color(0xFF4DB6AC),
    'secondaryColor': const Color(0xFF112D34),
    'tertiaryColor': const Color(0xFF1E3D42),
    'onPrimary': const Color(0xFF80CBC4),
    'onSecondary': const Color(0xFF0B1E24),
    'textColor': Colors.white,
    'subTextColor': const Color(0xFFB0B0B0),
    'backgroundColor': const Color(0xFF0B1E24),
    'onBackgroundContainer': const Color(0xFF10292F),
    'backgroundContainer': const Color(0xFF132F35),
    'oppositeColor': const Color(0xFFFFFFFF),
    'fillColor': const Color(0xFF16363C),
    'errorColor': const Color(0xFFFF8A80),
    'primaryTextColor': const Color(0xFF4DB6AC),
    'accentColor': const Color(0xFF26A69A),
    'scaffoldBackgroundColor': const Color(0xFF0B1E24),
    'fabColor': const Color(0xFF4DB6AC),
    'iconColor': Colors.white70,
    'bottomNavBarColor': const Color(0xFF112D34),
    'bottomNavBarSelectedItemColor': const Color(0xFF4DB6AC),
    'bottomNavBarUnselectedItemColor': Colors.white54,
  };

  // --- Getters (Unchanged) ---
  dynamic get getCurrentTheme =>
      isDarkMode.value ? darkTheme : lightTheme;

  dynamic get getTextColor =>
      isDarkMode.value ? darkThemeColors['textColor'] : lightThemeColors['textColor'];

  dynamic get getSubTextColor =>
      isDarkMode.value ? darkThemeColors['subTextColor'] : lightThemeColors['subTextColor'];

  dynamic get getBackgroundColor =>
      isDarkMode.value ? darkThemeColors['backgroundColor'] : lightThemeColors['backgroundColor'];

  dynamic get getOppositeColor =>
      isDarkMode.value ? darkThemeColors['oppositeColor'] : lightThemeColors['oppositeColor'];

  dynamic get getFillColor =>
      isDarkMode.value ? darkThemeColors['fillColor'] : lightThemeColors['fillColor'];

  dynamic get getPrimaryColor =>
      isDarkMode.value ? darkThemeColors['primaryColor'] : lightThemeColors['primaryColor'];

  dynamic get getSecondaryColor =>
      isDarkMode.value ? darkThemeColors['secondaryColor'] : lightThemeColors['secondaryColor'];

  dynamic get getTertiaryColor =>
      isDarkMode.value ? darkThemeColors['tertiaryColor'] : lightThemeColors['tertiaryColor'];

  dynamic get getOnPrimaryColor =>
      isDarkMode.value ? darkThemeColors['onPrimary'] : lightThemeColors['onPrimary'];

  dynamic get getOnSecondaryColor =>
      isDarkMode.value ? darkThemeColors['onSecondary'] : lightThemeColors['onSecondary'];

  dynamic get getOnBackgroundContainerColor => isDarkMode.value
      ? darkThemeColors['onBackgroundContainer']
      : lightThemeColors['onBackgroundContainer'];

  dynamic get getBackgroundContainerColor => isDarkMode.value
      ? darkThemeColors['backgroundContainer']
      : lightThemeColors['backgroundContainer'];

  dynamic get getErrorColor =>
      isDarkMode.value ? darkThemeColors['errorColor'] : lightThemeColors['errorColor'];

  dynamic get getPrimaryTextColor =>
      isDarkMode.value ? darkThemeColors['primaryTextColor'] : lightThemeColors['primaryTextColor'];

  dynamic get getAccentColor =>
      isDarkMode.value ? darkThemeColors['accentColor'] : lightThemeColors['accentColor'];

  dynamic get getScaffoldBackgroundColor => isDarkMode.value
      ? darkThemeColors['scaffoldBackgroundColor']
      : lightThemeColors['scaffoldBackgroundColor'];

  dynamic get getFabColor =>
      isDarkMode.value ? darkThemeColors['fabColor'] : lightThemeColors['fabColor'];

  dynamic get getIconColor =>
      isDarkMode.value ? darkThemeColors['iconColor'] : lightThemeColors['iconColor'];

  dynamic get getBottomNavBarColor => isDarkMode.value
      ? darkThemeColors['bottomNavBarColor']
      : lightThemeColors['bottomNavBarColor'];

  dynamic get getBottomNavBarSelectedItemColor => isDarkMode.value
      ? darkThemeColors['bottomNavBarSelectedItemColor']
      : lightThemeColors['bottomNavBarSelectedItemColor'];

  dynamic get getBottomNavBarUnselectedItemColor => isDarkMode.value
      ? darkThemeColors['bottomNavBarUnselectedItemColor']
      : lightThemeColors['bottomNavBarUnselectedItemColor'];

  Color get getShadowColor => isDarkMode.value ? Colors.black : Colors.grey.shade400;

  @override
  void onInit() {
    super.onInit();
    _loadThemeFromPreferences();
  }

  Future<void> toggleTheme(BuildContext context) async {
    isDarkMode.value = !isDarkMode.value;
    await _saveThemeToPreferences(isDarkMode.value);
    ThemeSwitcher.of(context).changeTheme(
      theme: isDarkMode.value ? ThemeController.darkTheme : ThemeController.lightTheme,
      isReversed: isDarkMode.value,
    );
  }

  void _loadThemeFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool(_key) ?? false;
  }

  Future<void> _saveThemeToPreferences(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, isDarkMode);
  }
}
