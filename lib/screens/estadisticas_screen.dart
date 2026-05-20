import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/estadistica_service.dart';
import '../services/theme_provider.dart';
import '../utils/responsive_helper.dart';
import '../utils/snackbar_helper.dart';
import '../utils/currency_helper.dart';
import '../widgets/card_container.dart';

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen> {
  final _estadisticaService = EstadisticaService();
  final _authService = AuthService();
  List<Estadistica> _estadisticas = [];
  bool _isLoading = false;

  static const List<Color> _colores = [
    Color(0xFFE74C3C),
    Color(0xFF3498DB),
    Color(0xFF27AE60),
    Color(0xFFF39C12),
    Color(0xFF9B59B6),
    Color(0xFF1ABC9C),
    Color(0xFFE67E22),
    Color(0xFF2ECC71),
    Color(0xFFE91E63),
    Color(0xFF00BCD4),
  ];

  double get _totalGastado =>
      _estadisticas.fold<double>(0, (sum, e) => sum + e.total);

  @override
  void initState() {
    super.initState();
    _cargarEstadisticas();
  }

  Future<void> _cargarEstadisticas() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await _authService.getToken();
      if (token != null) {
        final estadisticas = await _estadisticaService.getEstadisticasGastos(token);
        if (mounted) {
          setState(() {
            _estadisticas = estadisticas;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        context.showErrorSnackBar('Error: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;
    final textPrimary = AppTheme.textPrimary(context);
    final textSecondary = AppTheme.textSecondary(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: _cargarEstadisticas,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding, vertical: r.verticalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            if (_isLoading && _estadisticas.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (_estadisticas.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(r.isSmallScreen ? 24 : 32),
                  child: Column(
                    children: [
                      SizedBox(height: r.isSmallScreen ? 40 : 64),
                      Icon(Icons.pie_chart_outline, size: r.isSmallScreen ? 48 : 64, color: textSecondary),
                      const SizedBox(height: 16),
                      Text(
                        'No hay gastos registrados',
                        style: TextStyle(color: textSecondary, fontSize: r.subtitleFontSize),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Registra gastos para ver estadísticas',
                        style: TextStyle(color: textSecondary, fontSize: r.bodyFontSize),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Container(
                padding: EdgeInsets.symmetric(horizontal: r.isSmallScreen ? 12 : 16, vertical: r.isSmallScreen ? 8 : 12),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkBgSecondary : const Color(0xFF2C3E50),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total gastado:',
                      style: TextStyle(
                        color: isDark ? AppTheme.darkTextPrimary : Colors.white,
                        fontSize: r.isSmallScreen ? 13 : 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        CurrencyHelper.formatCOP(_totalGastado),
                        style: TextStyle(
                          color: isDark ? AppTheme.darkTextPrimary : Colors.white,
                          fontSize: r.isSmallScreen ? 16 : 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: r.isSmallScreen ? 12 : 16),
              CardContainer(
                padding: EdgeInsets.all(r.isSmallScreen ? 12 : 16),
                borderRadius: 12,
                child: Column(
                  children: [
                    SizedBox(
                      height: r.isSmallScreen ? 220 : 280,
                      child: PieChart(
                        PieChartData(
                          pieTouchData: PieTouchData(
                            touchCallback: (FlTouchEvent event, pieTouchResponse) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    pieTouchResponse == null ||
                                    pieTouchResponse.touchedSection == null) {
                                  _touchedIndex = -1;
                                  return;
                                }
                                _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                          sections: _buildSections(r),
                          centerSpaceRadius: 0,
                          sectionsSpace: 2,
                        ),
                      ),
                    ),
                    SizedBox(height: r.isSmallScreen ? 20 : 32),
                    Wrap(
                      spacing: r.isSmallScreen ? 8 : 16,
                      runSpacing: r.isSmallScreen ? 4 : 8,
                      alignment: WrapAlignment.center,
                      children: _estadisticas.asMap().entries.map((entry) {
                        final index = entry.key;
                        final estadistica = entry.value;
                        final color = _colores[index % _colores.length];
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: r.isSmallScreen ? 10 : 12,
                              height: r.isSmallScreen ? 10 : 12,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              estadistica.categoria,
                              style: TextStyle(
                                fontSize: r.isSmallScreen ? 10 : 12,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              SizedBox(height: r.isSmallScreen ? 12 : 16),
              CardContainer(
                padding: EdgeInsets.all(r.isSmallScreen ? 12 : 16),
                borderRadius: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: r.isSmallScreen ? 8 : 12, vertical: r.isSmallScreen ? 6 : 10),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkBgSecondary : const Color(0xFF2C3E50),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: Text(
                              'Categoría',
                              style: TextStyle(
                                fontSize: r.isSmallScreen ? 10 : 12,
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppTheme.darkTextPrimary : Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Total',
                              style: TextStyle(
                                fontSize: r.isSmallScreen ? 10 : 12,
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppTheme.darkTextPrimary : Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '%',
                              style: TextStyle(
                                fontSize: r.isSmallScreen ? 10 : 12,
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppTheme.darkTextPrimary : Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: r.isSmallScreen ? 4 : 8),
                    ...(_estadisticas.asMap().entries.map((entry) {
                      final index = entry.key;
                      final estadistica = entry.value;
                      final color = _colores[index % _colores.length];
                      final porcentaje = _totalGastado > 0
                          ? (estadistica.total / _totalGastado * 100)
                          : 0.0;

                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: r.isSmallScreen ? 8 : 12, vertical: r.isSmallScreen ? 8 : 12),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppTheme.border(context)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: Text(
                                estadistica.categoria,
                                style: TextStyle(
                                  fontSize: r.isSmallScreen ? 11 : 13,
                                  fontWeight: FontWeight.w400,
                                  color: textPrimary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  CurrencyHelper.formatCOP(estadistica.total),
                                  style: TextStyle(
                                    fontSize: r.isSmallScreen ? 11 : 13,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                '${porcentaje.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: r.isSmallScreen ? 11 : 13,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList()),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildSections(ResponsiveHelper r) {
    final radius = r.isSmallScreen ? 100.0 : 120.0;
    final touchedRadius = r.isSmallScreen ? 110.0 : 130.0;
    final fontSize = r.isSmallScreen ? 10.0 : 12.0;

    return _estadisticas.asMap().entries.map((entry) {
      final index = entry.key;
      final estadistica = entry.value;
      final color = _colores[index % _colores.length];
      final porcentaje = _totalGastado > 0
          ? (estadistica.total / _totalGastado * 100)
          : 0.0;
      final isTouched = index == _touchedIndex;

      return PieChartSectionData(
        color: color,
        value: estadistica.total,
        title: '${porcentaje.toStringAsFixed(1)}%',
        radius: isTouched ? touchedRadius : radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }
}
