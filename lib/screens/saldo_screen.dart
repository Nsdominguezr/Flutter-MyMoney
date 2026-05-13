import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/categoria_service.dart';
import '../services/theme_provider.dart';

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

  String _formatearCOP(double monto) {
    if (monto >= 1000000) {
      return 'COP ${(monto / 1000000).toStringAsFixed(1)}M';
    } else if (monto >= 1000) {
      return 'COP ${monto.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
    }
    return 'COP ${monto.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final bgCard = AppTheme.bgCard(context);
    final bgSecondary = AppTheme.bgSecondary(context);
    final textPrimary = AppTheme.textPrimary(context);
    final textSecondary = AppTheme.textSecondary(context);
    final borderColor = AppTheme.border(context);

    return RefreshIndicator(
      onRefresh: _cargarSaldos,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            if (_isLoading && _saldo == null)
              const Center(child: CircularProgressIndicator())
            else if (_saldo != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                decoration: BoxDecoration(
                  color: bgCard,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      offset: const Offset(0, 1),
                      blurRadius: 3,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      offset: const Offset(0, 4),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.account_balance_wallet, size: 18, color: textSecondary),
                        const SizedBox(width: 8),
                        Text(
                          'Mi Saldo Disponible',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: textSecondary,
                            letterSpacing: 0.04,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatearCOP(_saldo!.saldoActual),
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                        color: _saldo!.saldoActual >= 0
                            ? AppTheme.accentGreen
                            : AppTheme.accentRed,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Divider(color: borderColor),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        'Saldos por Categoría',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                          letterSpacing: -0.01,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_saldosCategoria.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No hay movimientos registrados',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      SizedBox(
                        height: 200,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final itemCount = _saldosCategoria.length;
                            final itemWidth = constraints.maxWidth / itemCount;
                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(itemCount, (index) {
                                  final saldoCat = _saldosCategoria[index];
                                  final isPositive = saldoCat.saldoTotal >= 0;
                                  return Container(
                                    width: itemWidth.clamp(120.0, 200.0),
                                    margin: EdgeInsets.only(right: index < itemCount - 1 ? 10 : 0),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: bgSecondary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.only(bottom: 10),
                                          decoration: BoxDecoration(
                                            border: Border(
                                              bottom: BorderSide(color: borderColor),
                                            ),
                                          ),
                                          child: Text(
                                            saldoCat.categoria,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                              color: textPrimary,
                                            ),
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Expanded(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    'Ingresos',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: textSecondary,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                  Text(
                                                    _formatearCOP(saldoCat.totalIngresos),
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: textPrimary,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    'Gastos',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: textSecondary,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                  Text(
                                                    _formatearCOP(saldoCat.totalGastos),
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: textPrimary,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Container(
                                                padding: const EdgeInsets.only(top: 6),
                                                decoration: BoxDecoration(
                                                  border: Border(
                                                    top: BorderSide(color: borderColor),
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      'Neto',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: textSecondary,
                                                        fontWeight: FontWeight.w600,
                                                        letterSpacing: 0.03,
                                                      ),
                                                    ),
                                                    Text(
                                                      _formatearCOP(saldoCat.saldoTotal),
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: isPositive
                                                            ? AppTheme.accentGreen
                                                            : AppTheme.accentRed,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ] else
              Container(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.account_balance_wallet, size: 64, color: textSecondary),
                    const SizedBox(height: 16),
                    Text(
                      'Cargando saldo...',
                      style: TextStyle(color: textSecondary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _cargarSaldos,
                      child: const Text('Reintentar'),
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
