import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/categoria_service.dart';
import '../services/theme_provider.dart';
import '../utils/responsive_helper.dart';
import '../utils/currency_helper.dart';
import '../widgets/card_container.dart';

class SaldoScreen extends StatefulWidget {
  const SaldoScreen({super.key});

  @override
  State<SaldoScreen> createState() => _SaldoScreenState();
}

class _SaldoScreenState extends State<SaldoScreen> {
  final _categoriaService = CategoriaService();
  final _authService = AuthService();
  Saldo? _saldo;
  List<SaldoCategoria> _saldosCategoria = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cargarSaldos();
  }

  Future<void> _cargarSaldos() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await _authService.getToken();
      if (token != null) {
        final saldo = await _categoriaService.getSaldo(token);
        final saldosCategoria = await _categoriaService.getSaldosPorCategoria(token);

        if (mounted) {
          setState(() {
            _saldo = saldo;
            _saldosCategoria = saldosCategoria;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.accentRed),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildSaldoRow(String label, String value, Color labelColor, Color valueColor, ResponsiveHelper r, bool isAmount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: r.smallFontSize,
            color: labelColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: r.smallFontSize,
                color: valueColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;
    final bgSecondary = AppTheme.bgSecondary(context);
    final textPrimary = AppTheme.textPrimary(context);
    final textSecondary = AppTheme.textSecondary(context);
    final borderColor = AppTheme.border(context);

    return RefreshIndicator(
      onRefresh: _cargarSaldos,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding, vertical: r.verticalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            if (_isLoading && _saldo == null)
              const Center(child: CircularProgressIndicator())
            else if (_saldo != null) ...[
              CardContainer(
                padding: r.cardPadding,
                borderRadius: 20,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.account_balance_wallet, size: r.isSmallScreen ? 14 : 18, color: textSecondary),
                        const SizedBox(width: 8),
                        Text(
                          'Mi Saldo Disponible',
                          style: TextStyle(
                            fontSize: r.scaleFont(12),
                            fontWeight: FontWeight.w500,
                            color: textSecondary,
                            letterSpacing: 0.04,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        CurrencyHelper.formatCOP(_saldo!.saldoActual),
                        style: TextStyle(
                          fontSize: r.balanceFontSize,
                          fontWeight: FontWeight.w700,
                          color: _saldo!.saldoActual >= 0
                              ? AppTheme.accentGreen
                              : AppTheme.accentRed,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    SizedBox(height: r.isSmallScreen ? 20 : 28),
                    Divider(color: borderColor),
                    SizedBox(height: r.isSmallScreen ? 16 : 24),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        'Saldos por Categoría',
                        style: TextStyle(
                          fontSize: r.scaleFont(14),
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                          letterSpacing: -0.01,
                        ),
                      ),
                    ),
                    SizedBox(height: r.isSmallScreen ? 12 : 16),
                    if (_saldosCategoria.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No hay movimientos registrados',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: r.bodyFontSize,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _saldosCategoria.map((saldoCat) {
                          final isPositive = saldoCat.saldoTotal >= 0;
                          final cardWidth = r.isSmallScreen ? 140.0 : 180.0;
                          return Container(
                            width: cardWidth,
                            padding: r.cardInternalPadding,
                            decoration: BoxDecoration(
                              color: bgSecondary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(color: borderColor),
                                    ),
                                  ),
                                  child: Text(
                                    saldoCat.categoria,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: r.isSmallScreen ? 11 : 13,
                                      color: textPrimary,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _buildSaldoRow('Ingresos', CurrencyHelper.formatCOP(saldoCat.totalIngresos), textSecondary, textPrimary, r, false),
                                _buildSaldoRow('Gastos', CurrencyHelper.formatCOP(saldoCat.totalGastos), textSecondary, textPrimary, r, false),
                                Container(
                                  padding: const EdgeInsets.only(top: 6),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(color: borderColor),
                                    ),
                                  ),
                                  child: _buildSaldoRow('Neto', CurrencyHelper.formatCOP(saldoCat.saldoTotal), textSecondary, isPositive ? AppTheme.accentGreen : AppTheme.accentRed, r, true),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ] else
              Container(
                padding: EdgeInsets.all(r.isSmallScreen ? 24 : 32),
                child: Column(
                  children: [
                    Icon(Icons.account_balance_wallet, size: r.isSmallScreen ? 48 : 64, color: textSecondary),
                    SizedBox(height: r.isSmallScreen ? 12 : 16),
                    Text(
                      'Cargando saldo...',
                      style: TextStyle(color: textSecondary, fontSize: r.bodyFontSize),
                    ),
                    SizedBox(height: r.isSmallScreen ? 12 : 16),
                    ElevatedButton(
                      onPressed: _cargarSaldos,
                      child: Text(
                        'Reintentar',
                        style: TextStyle(fontSize: r.scaleFont(14)),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}