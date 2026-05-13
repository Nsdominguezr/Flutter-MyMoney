import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}

class AppTheme {
  // Dark theme colors
  static const Color darkBgPrimary = Color(0xFF0d1a0f);
  static const Color darkBgCard = Color(0xFF122016);
  static const Color darkBgSecondary = Color(0xFF162a1a);
  static const Color darkBgHover = Color(0xFF1a2e1c);
  static const Color darkTextPrimary = Color(0xFFe0f0e1);
  static const Color darkTextSecondary = Color(0xFF7ab87e);
  static const Color darkBorder = Color(0xFF3a5e3e);
  static const Color accentGreen = Color(0xFF27AE60);
  static const Color accentRed = Color(0xFFff6b6b);

  // Light theme colors
  static const Color lightBgPrimary = Color(0xFFF5F5F7);
  static const Color lightBgCard = Colors.white;
  static const Color lightTextPrimary = Color(0xFF1D1D1F);
  static const Color lightTextSecondary = Color(0xFF86868B);
  static const Color lightBorder = Color(0xFFD2D2D7);

  static Color bgPrimary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBgPrimary : lightBgPrimary;

  static Color bgCard(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBgCard : lightBgCard;

  static Color bgSecondary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBgSecondary : lightBgPrimary;

  static Color textPrimary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextPrimary : lightTextPrimary;

  static Color textSecondary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextSecondary : lightTextSecondary;

  static Color border(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBorder : lightBorder;

  static Color hover(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBgHover : Colors.grey.shade200;

  static Color error(BuildContext context) => accentRed;

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: lightBgPrimary,
        colorScheme: const ColorScheme.light(
          primary: accentGreen,
          secondary: darkTextSecondary,
          surface: lightBgCard,
          error: accentRed,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: lightTextPrimary,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: accentGreen,
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: lightBgCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: accentGreen,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: false,
          border: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: lightBorder),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: accentGreen, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 0,
            vertical: 14,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: lightBgCard,
          selectedItemColor: accentGreen,
          unselectedItemColor: lightTextSecondary,
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
        dividerColor: const Color(0xFFE0E0E0),
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBgPrimary,
        colorScheme: const ColorScheme.dark(
          primary: accentGreen,
          secondary: darkTextSecondary,
          surface: darkBgCard,
          error: accentRed,
          onPrimary: Colors.white,
          onSecondary: darkBgPrimary,
          onSurface: darkTextPrimary,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: darkBgSecondary,
          foregroundColor: darkTextPrimary,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: darkBgCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: darkBorder, width: 0.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: darkTextSecondary,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: darkBgSecondary,
          border: UnderlineInputBorder(
            borderSide: const BorderSide(color: darkBorder),
          ),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: darkBorder),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: accentGreen, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: darkBgSecondary,
          selectedItemColor: darkTextSecondary,
          unselectedItemColor: darkBorder,
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
        dividerColor: darkBorder,
        hintColor: darkBorder,
        iconTheme: const IconThemeData(color: darkTextPrimary),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: darkTextPrimary),
          bodyMedium: TextStyle(color: darkTextPrimary),
          bodySmall: TextStyle(color: darkTextSecondary),
          titleLarge: TextStyle(color: darkTextPrimary),
          titleMedium: TextStyle(color: darkTextPrimary),
          titleSmall: TextStyle(color: darkTextSecondary),
        ),
      );
}
