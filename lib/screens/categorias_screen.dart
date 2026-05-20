import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/categoria_service.dart';
import '../services/theme_provider.dart';
import '../utils/responsive_helper.dart';
import '../utils/snackbar_helper.dart';
import '../widgets/card_container.dart';
import '../widgets/error_banner.dart';
import '../widgets/confirm_delete_dialog.dart';

class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});

  @override
  State<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _categoriaService = CategoriaService();
  final _authService = AuthService();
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
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _cargarCategorias() async {
    setState(() {
      _isLoading = true;
    });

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

  Future<void> _crearCategoria() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _errorMessage = null;
    });

    try {
      final token = await _authService.getToken();
      if (token != null) {
        final categoria = Categoria(nombre: _nombreController.text.trim());
        await _categoriaService.crearCategoria(categoria, token);

        if (mounted) {
          context.showSuccessSnackBar('Categoría creada');
          _nombreController.clear();
          _cargarCategorias();
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _eliminarCategoria(int id) async {
    final confirm = await showConfirmDeleteDialog(context, 'esta categoría');

    if (confirm == true) {
      try {
        final token = await _authService.getToken();
        if (token != null) {
          await _categoriaService.eliminarCategoria(id, token);
          if (mounted) {
            context.showSuccessSnackBar('Categoría eliminada');
            _cargarCategorias();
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
      onRefresh: _cargarCategorias,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding, vertical: r.verticalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            CardContainer(
              padding: EdgeInsets.all(r.isSmallScreen ? 16 : 24),
              borderRadius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gestionar Categorías',
                    style: TextStyle(
                      fontSize: r.scaleFont(20),
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: r.isSmallScreen ? 12 : 20),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nombreController,
                          style: TextStyle(
                            fontSize: r.scaleFont(16),
                            color: textPrimary,
                          ),
                          decoration: InputDecoration(
                            labelText: 'NOMBRE',
                            labelStyle: TextStyle(
                              fontSize: r.scaleFont(13),
                              fontWeight: FontWeight.w500,
                              color: textSecondary,
                              letterSpacing: 0.5,
                            ),
                            prefixIcon: Icon(
                              Icons.add,
                              color: textSecondary,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Ingresa un nombre';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: r.isSmallScreen ? 12 : 16),
                        SizedBox(
                          width: double.infinity,
                          height: r.isSmallScreen ? 44 : 48,
                          child: ElevatedButton(
                            onPressed: _crearCategoria,
                            child: Text(
                              'Crear',
                              style: TextStyle(
                                fontSize: r.scaleFont(14),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    SizedBox(height: r.isSmallScreen ? 8 : 12),
                    ErrorBanner(message: _errorMessage!),
                  ],
                ],
              ),
            ),
            SizedBox(height: r.isSmallScreen ? 16 : 24),
            if (_isLoading && _categorias.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (_categorias.isEmpty)
              Container(
                padding: EdgeInsets.all(r.isSmallScreen ? 24 : 32),
                child: Text(
                  'No hay categorías creadas',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: r.bodyFontSize,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ...(_categorias.map((categoria) {
                return Container(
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
                    contentPadding: EdgeInsets.symmetric(horizontal: r.isSmallScreen ? 12 : 16, vertical: r.isSmallScreen ? 2 : 4),
                    title: Text(
                      categoria.nombre,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: r.isSmallScreen ? 13 : 15,
                        color: textPrimary,
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        Icons.delete,
                        color: AppTheme.accentRed,
                        size: r.isSmallScreen ? 20 : 22,
                      ),
                      onPressed: () {
                        if (categoria.id != null) {
                          _eliminarCategoria(categoria.id!);
                        }
                      },
                    ),
                  ),
                );
              }).toList()),
          ],
        ),
      ),
    );
  }
}
