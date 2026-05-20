import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'services/theme_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyMoneyApp(),
    ),
  );
}

class MyMoneyApp extends StatefulWidget {
  const MyMoneyApp({super.key});

  @override
  State<MyMoneyApp> createState() => _MyMoneyAppState();
}

class _MyMoneyAppState extends State<MyMoneyApp> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<ThemeData> _themeAnimation;
  ThemeData _currentTheme = AppTheme.lightTheme;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _currentTheme = AppTheme.lightTheme;
    _themeAnimation = Tween<ThemeData>(
      begin: AppTheme.lightTheme,
      end: AppTheme.darkTheme,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateTheme(bool isDarkMode) {
    final targetTheme = isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme;
    if (_currentTheme != targetTheme) {
      _currentTheme = targetTheme;
      _themeAnimation = Tween<ThemeData>(
        begin: _themeAnimation.value,
        end: targetTheme,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        _updateTheme(themeProvider.isDarkMode);

        return AnimatedBuilder(
          animation: _themeAnimation,
          builder: (context, child) {
            return MaterialApp(
              title: 'MyMoney',
              debugShowCheckedModeBanner: false,
              theme: _themeAnimation.value,
              home: const LoginScreen(),
            );
          },
        );
      },
    );
  }
}
