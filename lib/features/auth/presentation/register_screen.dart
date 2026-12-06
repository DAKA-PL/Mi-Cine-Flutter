import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'auth_view_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Colores exclusivos de la pantalla de registro.
  static const Color _primaryColor = Color(0xFFB3262D);
  static const Color _backgroundColor = Color(0xFFF5F5F5);
  static const Color _whiteColor = Color(0xFFFFFFFF);
  static const Color _textColor = Color(0xFF000000);
  static const Color _borderColor = Color(0xFFBDBDBD);

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final viewModel = context.read<AuthViewModel>();

    final success = await viewModel.signUp(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success && viewModel.requiresEmailConfirmation) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: _whiteColor,
          title: const Text(
            'Confirma tu correo',
            style: TextStyle(color: _textColor, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Revisa tu correo electrónico y confirma '
            'tu cuenta antes de iniciar sesión.',
            style: TextStyle(color: _textColor),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: _primaryColor),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );

      if (!mounted) return;

      context.go('/login');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Diseño reutilizable de los campos del formulario.
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _textColor),
      floatingLabelStyle: const TextStyle(color: _primaryColor),
      prefixIcon: Icon(icon, color: _primaryColor),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: _whiteColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryColor, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryColor, width: 2),
      ),
      errorStyle: const TextStyle(color: _primaryColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _primaryColor,
        foregroundColor: _whiteColor,
        centerTitle: true,
        title: const Text(
          'Crear cuenta',
          style: TextStyle(color: _whiteColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.movie_creation_outlined,
                      size: 70,
                      color: _primaryColor,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Únete a Mi Cine',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _textColor,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Comienza a organizar tus películas',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _textColor, fontSize: 14),
                    ),

                    const SizedBox(height: 32),

                    TextFormField(
                      controller: _nameController,
                      enabled: !viewModel.isLoading,
                      textCapitalization: TextCapitalization.words,
                      cursorColor: _primaryColor,
                      style: const TextStyle(color: _textColor),
                      decoration: _inputDecoration(
                        label: 'Nombre completo',
                        icon: Icons.person_outline,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ingresa tu nombre.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _emailController,
                      enabled: !viewModel.isLoading,
                      keyboardType: TextInputType.emailAddress,
                      cursorColor: _primaryColor,
                      style: const TextStyle(color: _textColor),
                      decoration: _inputDecoration(
                        label: 'Correo electrónico',
                        icon: Icons.email_outlined,
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';

                        if (email.isEmpty) {
                          return 'Ingresa tu correo electrónico.';
                        }

                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(email)) {
                          return 'Ingresa un correo válido.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _passwordController,
                      enabled: !viewModel.isLoading,
                      obscureText: _obscurePassword,
                      cursorColor: _primaryColor,
                      style: const TextStyle(color: _textColor),
                      decoration: _inputDecoration(
                        label: 'Contraseña',
                        icon: Icons.lock_outline,
                        suffixIcon: IconButton(
                          color: _primaryColor,
                          tooltip: _obscurePassword
                              ? 'Mostrar contraseña'
                              : 'Ocultar contraseña',
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingresa una contraseña.';
                        }

                        if (value.length < 8) {
                          return 'Utiliza al menos 8 caracteres.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _confirmPasswordController,
                      enabled: !viewModel.isLoading,
                      obscureText: _obscureConfirmPassword,
                      cursorColor: _primaryColor,
                      style: const TextStyle(color: _textColor),
                      decoration: _inputDecoration(
                        label: 'Confirmar contraseña',
                        icon: Icons.lock_outline,
                        suffixIcon: IconButton(
                          color: _primaryColor,
                          tooltip: _obscureConfirmPassword
                              ? 'Mostrar contraseña'
                              : 'Ocultar contraseña',
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Confirma tu contraseña.';
                        }

                        if (value != _passwordController.text) {
                          return 'Las contraseñas no coinciden.';
                        }

                        return null;
                      },
                    ),

                    if (viewModel.errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        viewModel.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _primaryColor),
                      ),
                    ],

                    const SizedBox(height: 24),

                    FilledButton(
                      onPressed: viewModel.isLoading ? null : _register,
                      style: FilledButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: _whiteColor,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: viewModel.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _primaryColor,
                              ),
                            )
                          : const Text('Registrarse'),
                    ),

                    const SizedBox(height: 16),

                    TextButton(
                      onPressed: viewModel.isLoading
                          ? null
                          : () {
                              viewModel.clearError();
                              context.go('/login');
                            },
                      style: TextButton.styleFrom(
                        foregroundColor: _primaryColor,
                        textStyle: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      child: const Text(
                        '¿Ya tienes una cuenta? Inicia sesión',
                        textAlign: TextAlign.center,
                      ),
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
