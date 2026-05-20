import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/theme_provider.dart';
import '../utils/responsive_helper.dart';
import 'login_screen.dart';
import 'transaccion_screen.dart';
import 'saldo_screen.dart';
import 'historial_screen.dart';
import 'categorias_screen.dart';
import 'estadisticas_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _authService = AuthService();
  String _nombreUsuario = '';

  final List<Widget> _screens = [
    const TransaccionScreen(),
    const SaldoScreen(),
    const HistorialScreen(),
    const EstadisticasScreen(),
    const CategoriasScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _cargarNombreUsuario();
  }

  Future<void> _cargarNombreUsuario() async {
    final nombre = await _authService.getNombre();
    if (mounted && nombre != null) {
      setState(() {
        _nombreUsuario = nombre;
      });
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: r.isSmallScreen ? 50 : 56,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (_nombreUsuario.isNotEmpty)
              SizedBox(
                width: r.isSmallScreen ? 50 : 70,
                child: Text(
                  _nombreUsuario,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: r.isSmallScreen ? 12 : 14,
                    color: isDark ? AppTheme.darkTextPrimary : Colors.white70,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              )
            else
              SizedBox(width: r.isSmallScreen ? 50 : 70),
            Flexible(
              child: Text(
                'MyMoney',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: r.isSmallScreen ? 18 : 20,
                  color: isDark ? AppTheme.darkTextPrimary : Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: r.isSmallScreen ? 50 : 70),
          ],
        ),
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return IconButton(
                icon: Icon(
                  themeProvider.isDarkMode
                      ? Icons.light_mode
                      : Icons.dark_mode,
                  color: isDark ? AppTheme.darkTextPrimary : Colors.white70,
                ),
                onPressed: () => themeProvider.toggleTheme(),
              );
            },
          ),
          IconButton(
            icon: Icon(
              Icons.logout,
              color: isDark ? AppTheme.darkTextPrimary : Colors.white70,
            ),
            onPressed: _logout,
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.appBarTheme.backgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              offset: const Offset(0, -2),
              blurRadius: 8,
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: r.isSmallScreen ? 50 : 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.add, 'Agregar', theme, r),
                _buildNavItem(1, Icons.account_balance_wallet_outlined, 'Saldo', theme, r),
                _buildNavItem(2, Icons.receipt_long_outlined, 'Historial', theme, r),
                _buildNavItem(3, Icons.pie_chart_outline, 'Estadísticas', theme, r),
                _buildNavItem(4, Icons.category_outlined, 'Categorías', theme, r),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, ThemeData theme, ResponsiveHelper r) {
    final isActive = _currentIndex == index;
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = isDark ? AppTheme.darkTextSecondary : Colors.white;
    final inactiveColor = isDark ? AppTheme.darkBorder : Colors.white60;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: r.isSmallScreen ? 6 : 10, vertical: r.isSmallScreen ? 2 : 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: isActive ? activeColor.withValues(alpha: 0.15) : Colors.transparent,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: r.isSmallScreen ? 18 : 24,
              color: isActive ? activeColor : inactiveColor,
            ),
            SizedBox(height: r.isSmallScreen ? 0 : 2),
            Text(
              label,
              style: TextStyle(
                fontSize: r.isSmallScreen ? 8 : 11,
                color: isActive ? activeColor : inactiveColor,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
