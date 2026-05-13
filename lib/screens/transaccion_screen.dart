import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/transaccion_service.dart';
import '../services/categoria_service.dart';
import '../services/theme_provider.dart';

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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transacción guardada'),
              backgroundColor: AppTheme.accentGreen,
            ),
          );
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
    final bgCard = AppTheme.bgCard(context);
    final bgSecondary = AppTheme.bgSecondary(context);
    final textPrimary = AppTheme.textPrimary(context);
    final textSecondary = AppTheme.textSecondary(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(28),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Registrar Movimiento',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Agrega tus ingresos y gastos',
                    style: TextStyle(
                      fontSize: 14,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                              padding: const EdgeInsets.symmetric(vertical: 12),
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
                                    size: 18,
                                    color: _tipoSeleccionado == 'ingreso'
                                        ? AppTheme.accentGreen
                                        : textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Ingreso',
                                    style: TextStyle(
                                      fontSize: 14,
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
                              padding: const EdgeInsets.symmetric(vertical: 12),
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
                                    size: 18,
                                    color: _tipoSeleccionado == 'gasto'
                                        ? AppTheme.accentRed
                                        : textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Gasto',
                                    style: TextStyle(
                                      fontSize: 14,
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
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _montoController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                    decoration: InputDecoration(
                      labelText: 'MONTO',
                      labelStyle: TextStyle(
                        fontSize: 13,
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
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _descripcionController,
                    maxLength: 255,
                    style: TextStyle(
                      fontSize: 16,
                      color: textPrimary,
                    ),
                    decoration: InputDecoration(
                      labelText: 'DESCRIPCIÓN (OPCIONAL)',
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                        letterSpacing: 0.5,
                      ),
                      prefixIcon: Icon(Icons.description, color: textSecondary),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'CATEGORÍA',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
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
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: isSelected ? Colors.white : textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 24),
                  if (_errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.accentRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: AppTheme.accentRed,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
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
                          : const Text(
                              'Guardar',
                              style: TextStyle(
                                fontSize: 16,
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
