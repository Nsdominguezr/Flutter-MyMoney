import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/transaccion_service.dart';
import '../services/categoria_service.dart';
import '../services/theme_provider.dart';
import '../utils/responsive_helper.dart';
import '../utils/snackbar_helper.dart';
import '../widgets/card_container.dart';
import '../widgets/error_banner.dart';

class TransaccionScreen extends StatefulWidget {
  const TransaccionScreen({super.key});

  @override
  State<TransaccionScreen> createState() => _TransaccionScreenState();
}

class _TransaccionScreenState extends State<TransaccionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _transaccionService = TransaccionService();
  final _categoriaService = CategoriaService();
  final _authService = AuthService();

  String _tipoSeleccionado = 'gasto';
  int? _categoriaSeleccionada;
  List<Categoria> _categorias = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _cargarCategorias();
  }

  @override
  void dispose() {
    _montoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _cargarCategorias() async {
    try {
      final token = await _authService.getToken();
      if (token != null) {
        final categorias = await _categoriaService.getCategorias(token);
        if (mounted) {
          setState(() {
            _categorias = categorias;
          });
        }
      }
    } catch (e) {
      // Silenciosamente manejar error
    }
  }

  Future<void> _guardarTransaccion() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoriaSeleccionada == null) {
      setState(() {
        _errorMessage = 'Selecciona una categoría';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = await _authService.getToken();
      if (token != null) {
        final transaccion = Transaccion(
          monto: double.parse(_montoController.text.replaceAll(',', '.')),
          descripcion: _descripcionController.text.trim(),
          tipo: _tipoSeleccionado,
          idCategoria: _categoriaSeleccionada,
        );

        await _transaccionService.crearTransaccion(transaccion, token);

        if (mounted) {
          context.showSuccessSnackBar('Transacción guardada');
          _montoController.clear();
          _descripcionController.clear();
          setState(() {
            _categoriaSeleccionada = null;
            _tipoSeleccionado = 'gasto';
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;
    final bgCard = AppTheme.bgCard(context);
    final bgSecondary = AppTheme.bgSecondary(context);
    final textPrimary = AppTheme.textPrimary(context);
    final textSecondary = AppTheme.textSecondary(context);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding, vertical: r.verticalPadding),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            CardContainer(
              padding: EdgeInsets.all(r.isSmallScreen ? 20 : 28),
              borderRadius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Registrar Movimiento',
                    style: TextStyle(
                      fontSize: r.scaleFont(24),
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Agrega tus ingresos y gastos',
                    style: TextStyle(
                      fontSize: r.subtitleFontSize,
                      color: textSecondary,
                    ),
                  ),
                  SizedBox(height: r.isSmallScreen ? 16 : 24),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: r.isSmallScreen ? 10 : 14, vertical: r.isSmallScreen ? 8 : 12),
                    decoration: BoxDecoration(
                      color: bgSecondary,
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _tipoSeleccionado = 'ingreso'),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: r.isSmallScreen ? 8 : 12),
                              decoration: BoxDecoration(
                                color: _tipoSeleccionado == 'ingreso'
                                    ? bgCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: _tipoSeleccionado == 'ingreso'
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.1),
                                          offset: const Offset(0, 1),
                                          blurRadius: 3,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.arrow_upward,
                                    size: r.isSmallScreen ? 14 : 18,
                                    color: _tipoSeleccionado == 'ingreso'
                                        ? AppTheme.accentGreen
                                        : textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Ingreso',
                                    style: TextStyle(
                                      fontSize: r.isSmallScreen ? 12 : 14,
                                      fontWeight: FontWeight.w500,
                                      color: _tipoSeleccionado == 'ingreso'
                                          ? textPrimary
                                          : textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _tipoSeleccionado = 'gasto'),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: r.isSmallScreen ? 8 : 12),
                              decoration: BoxDecoration(
                                color: _tipoSeleccionado == 'gasto'
                                    ? bgCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: _tipoSeleccionado == 'gasto'
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.1),
                                          offset: const Offset(0, 1),
                                          blurRadius: 3,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.arrow_downward,
                                    size: r.isSmallScreen ? 14 : 18,
                                    color: _tipoSeleccionado == 'gasto'
                                        ? AppTheme.accentRed
                                        : textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Gasto',
                                    style: TextStyle(
                                      fontSize: r.isSmallScreen ? 12 : 14,
                                      fontWeight: FontWeight.w500,
                                      color: _tipoSeleccionado == 'gasto'
                                          ? textPrimary
                                          : textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: r.isSmallScreen ? 16 : 24),
                  TextFormField(
                    controller: _montoController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(
                      fontSize: r.scaleFont(24),
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                    decoration: InputDecoration(
                      labelText: 'MONTO',
                      labelStyle: TextStyle(
                        fontSize: r.scaleFont(13),
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                        letterSpacing: 0.5,
                      ),
                      prefixIcon: Icon(Icons.attach_money, color: textSecondary),
                      prefixStyle: TextStyle(
                        fontSize: 18,
                        color: textSecondary,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ingresa el monto';
                      }
                      final monto = double.tryParse(value.replaceAll(',', '.'));
                      if (monto == null || monto <= 0) {
                        return 'Ingresa un monto válido';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: r.isSmallScreen ? 16 : 20),
                  TextFormField(
                    controller: _descripcionController,
                    maxLength: 255,
                    style: TextStyle(
                      fontSize: r.scaleFont(16),
                      color: textPrimary,
                    ),
                    decoration: InputDecoration(
                      labelText: 'DESCRIPCIÓN (OPCIONAL)',
                      labelStyle: TextStyle(
                        fontSize: r.scaleFont(13),
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                        letterSpacing: 0.5,
                      ),
                      prefixIcon: Icon(Icons.description, color: textSecondary),
                    ),
                  ),
                  SizedBox(height: r.isSmallScreen ? 16 : 20),
                  Text(
                    'CATEGORÍA',
                    style: TextStyle(
                      fontSize: r.scaleFont(13),
                      fontWeight: FontWeight.w500,
                      color: textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: r.isSmallScreen ? 8 : 12),
                  if (_categorias.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categorias.map((categoria) {
                        final isSelected = _categoriaSeleccionada == categoria.id;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _categoriaSeleccionada = categoria.id;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: r.isSmallScreen ? 10 : 14,
                              vertical: r.isSmallScreen ? 6 : 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.accentGreen
                                  : bgSecondary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              categoria.nombre,
                              style: TextStyle(
                                fontSize: r.scaleFont(14),
                                fontWeight: FontWeight.w500,
                                color: isSelected ? Colors.white : textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  SizedBox(height: r.isSmallScreen ? 16 : 24),
                  if (_errorMessage != null)
                    ErrorBanner(message: _errorMessage!),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _guardarTransaccion,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Guardar',
                              style: TextStyle(
                                fontSize: r.scaleFont(16),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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
