import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/theme_provider.dart';
import '../utils/responsive_helper.dart';
import '../widgets/card_container.dart';
import '../widgets/error_banner.dart';
import 'registro_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.login(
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
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                      'Tu app de finanzas personales',
                      style: TextStyle(
                        fontSize: r.scaleFont(14),
                        color: textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: r.isSmallScreen ? 28 : 40),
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
                          return 'Ingresa tu contraseña';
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
                        onPressed: _isLoading ? null : _login,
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
                                'Iniciar Sesión',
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
                          '¿No tienes cuenta? ',
                          style: TextStyle(
                            fontSize: r.scaleFont(14),
                            color: textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const RegistroScreen()),
                            );
                          },
                          child: Text(
                            'Regístrate',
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