import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/transaccion_service.dart';
import '../services/theme_provider.dart';
import '../utils/responsive_helper.dart';
import '../utils/snackbar_helper.dart';
import '../utils/currency_helper.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  final _transaccionService = TransaccionService();
  final _authService = AuthService();
  List<Transaccion> _transacciones = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cargarTransacciones();
  }

  Future<void> _cargarTransacciones() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await _authService.getToken();
      if (token != null) {
        final transacciones = await _transaccionService.getTransacciones(token);
        if (mounted) {
          setState(() {
            _transacciones = transacciones;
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

  Future<void> _eliminarTransaccion(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar transacción'),
        content: const Text('¿Estás seguro de eliminar esta transacción?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: AppTheme.accentRed)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final token = await _authService.getToken();
        if (token != null) {
          await _transaccionService.eliminarTransaccion(id, token);
          if (mounted) {
            context.showSuccessSnackBar('Transacción eliminada');
            _cargarTransacciones();
          }
        }
      } catch (e) {
        if (mounted) {
          context.showErrorSnackBar('Error: $e');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;
    final bgCard = AppTheme.bgCard(context);
    final textPrimary = AppTheme.textPrimary(context);
    final textSecondary = AppTheme.textSecondary(context);

    return RefreshIndicator(
      onRefresh: _cargarTransacciones,
      child: _isLoading && _transacciones.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _transacciones.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long, size: r.isSmallScreen ? 48 : 64, color: textSecondary),
                      const SizedBox(height: 16),
                      Text(
                        'No hay transacciones',
                        style: TextStyle(color: textSecondary, fontSize: r.subtitleFontSize),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Registra tu primer movimiento',
                        style: TextStyle(color: textSecondary, fontSize: r.bodyFontSize),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(r.isSmallScreen ? 12.0 : 16.0),
                  itemCount: _transacciones.length,
                  itemBuilder: (context, index) {
                    final transaccion = _transacciones[index];
                    final isIngreso = transaccion.tipo == 'ingreso';
                    final isPositive = isIngreso;
                    final color = isIngreso ? AppTheme.accentGreen : AppTheme.accentRed;
                    final icon = isIngreso ? Icons.arrow_upward : Icons.arrow_downward;

                    return Dismissible(
                      key: Key(transaccion.id.toString()),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (direction) async {
                        return await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Eliminar'),
                            content: const Text('¿Eliminar esta transacción?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancelar'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text(
                                  'Eliminar',
                                  style: TextStyle(color: AppTheme.accentRed),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (direction) {
                        if (transaccion.id != null) {
                          _eliminarTransaccion(transaccion.id!);
                        }
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: EdgeInsets.only(right: r.isSmallScreen ? 12 : 16),
                        decoration: BoxDecoration(
                          color: AppTheme.accentRed,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.delete, color: Colors.white, size: r.isSmallScreen ? 20 : 24),
                      ),
                      child: Container(
                        margin: EdgeInsets.only(bottom: r.isSmallScreen ? 8 : 10),
                        decoration: BoxDecoration(
                          color: bgCard,
                          borderRadius: BorderRadius.circular(12),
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
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(horizontal: r.isSmallScreen ? 12 : 16, vertical: r.isSmallScreen ? 4 : 8),
                          leading: Container(
                            width: r.isSmallScreen ? 36 : 44,
                            height: r.isSmallScreen ? 36 : 44,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, color: color, size: r.isSmallScreen ? 16 : 22),
                          ),
                          title: Text(
                            transaccion.descripcion.isNotEmpty
                                ? transaccion.descripcion
                                : (isIngreso ? 'Ingreso' : 'Gasto'),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: r.isSmallScreen ? 13 : 15,
                              color: textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            '${transaccion.fecha ?? ''} · ${transaccion.categoria ?? ''}',
                            style: TextStyle(
                              fontSize: r.isSmallScreen ? 11 : 13,
                              color: textSecondary,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  '${isPositive ? '+' : '-'}COP ${CurrencyHelper.formatCOPvalue(transaccion.monto)}',
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w700,
                                    fontSize: r.isSmallScreen ? 13 : 16,
                                  ),
                                ),
                              ),
                              SizedBox(width: r.isSmallScreen ? 4 : 8),
                              GestureDetector(
                                onTap: () => _eliminarTransaccion(transaccion.id!),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.delete_outline,
                                    color: textSecondary,
                                    size: r.isSmallScreen ? 18 : 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
