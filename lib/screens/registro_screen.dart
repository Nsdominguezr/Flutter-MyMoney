import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/theme_provider.dart';
import '../utils/responsive_helper.dart';
import '../widgets/card_container.dart';
import '../widgets/error_banner.dart';
import 'home_screen.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _registro() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.registro(
        _nombreController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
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
    final textPrimary = AppTheme.textPrimary(context);
    final textSecondary = AppTheme.textSecondary(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: r.isSmallScreen ? 50 : 56,
        title: Text(
          'Crear Cuenta',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: r.scaleFont(18),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.isSmallScreen ? 16 : 24.0),
            child: CardContainer(
              padding: EdgeInsets.all(r.isSmallScreen ? 24 : 32),
              borderRadius: 20,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: r.isSmallScreen ? 8 : 16),
                    Text(
                      '💰',
                      style: TextStyle(fontSize: r.isSmallScreen ? 48 : 56),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: r.isSmallScreen ? 12 : 16),
                    Text(
                      'MyMoney',
                      style: TextStyle(
                        fontSize: r.scaleFont(28),
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Crea tu cuenta gratuita',
                      style: TextStyle(
                        fontSize: r.scaleFont(14),
                        color: textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: r.isSmallScreen ? 28 : 40),
                    TextFormField(
                      controller: _nombreController,
                      textCapitalization: TextCapitalization.words,
                      style: TextStyle(
                        fontSize: r.scaleFont(16),
                        color: textPrimary,
                      ),
                      decoration: InputDecoration(
                        labelText: 'NOMBRE COMPLETO',
                        labelStyle: TextStyle(
                          fontSize: r.scaleFont(13),
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                          letterSpacing: 0.5,
                        ),
                        prefixIcon: Icon(Icons.person, color: textSecondary),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingresa tu nombre';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: r.isSmallScreen ? 16 : 24),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: TextStyle(
                        fontSize: r.scaleFont(16),
                        color: textPrimary,
                      ),
                      decoration: InputDecoration(
                        labelText: 'EMAIL',
                        labelStyle: TextStyle(
                          fontSize: r.scaleFont(13),
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                          letterSpacing: 0.5,
                        ),
                        prefixIcon: Icon(Icons.email, color: textSecondary),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingresa tu email';
                        }
                        if (!value.contains('@')) {
                          return 'Ingresa un email válido';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: r.isSmallScreen ? 16 : 24),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      style: TextStyle(
                        fontSize: r.scaleFont(16),
                        color: textPrimary,
                      ),
                      decoration: InputDecoration(
                        labelText: 'CONTRASEÑA',
                        labelStyle: TextStyle(
                          fontSize: r.scaleFont(13),
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                          letterSpacing: 0.5,
                        ),
                        prefixIcon: Icon(Icons.lock, color: textSecondary),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingresa una contraseña';
                        }
                        if (value.length < 6) {
                          return 'La contraseña debe tener al menos 6 caracteres';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: r.isSmallScreen ? 16 : 24),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: true,
                      style: TextStyle(
                        fontSize: r.scaleFont(16),
                        color: textPrimary,
                      ),
                      decoration: InputDecoration(
                        labelText: 'CONFIRMAR CONTRASEÑA',
                        labelStyle: TextStyle(
                          fontSize: r.scaleFont(13),
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                          letterSpacing: 0.5,
                        ),
                        prefixIcon: Icon(Icons.lock_outline, color: textSecondary),
                      ),
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return 'Las contraseñas no coinciden';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: r.isSmallScreen ? 12 : 16),
                    if (_errorMessage != null)
                      ErrorBanner(message: _errorMessage!),
                    SizedBox(
                      width: double.infinity,
                      height: r.isSmallScreen ? 44 : 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _registro,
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
                                'Registrarse',
                                style: TextStyle(
                                  fontSize: r.scaleFont(16),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    SizedBox(height: r.isSmallScreen ? 16 : 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '¿Ya tienes cuenta? ',
                          style: TextStyle(
                            fontSize: r.scaleFont(14),
                            color: textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            'Inicia Sesión',
                            style: TextStyle(
                              fontSize: r.scaleFont(14),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}