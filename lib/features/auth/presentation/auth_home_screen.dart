import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'auth_view_model.dart';

class AuthHomeScreen extends StatelessWidget {
  const AuthHomeScreen({super.key});

  // Colores exclusivos de la pantalla de bienvenida.
  static const Color _primaryColor = Color(0xFFB3262D);
  static const Color _backgroundColor = Color(0xFFF5F5F5);
  static const Color _whiteColor = Color(0xFFFFFFFF);
  static const Color _textColor = Color(0xFF000000);
  static const Color _successColor = Color(0xFF286D3C);

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final user = viewModel.user;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _primaryColor,
        foregroundColor: _whiteColor,
        centerTitle: true,
        title: const Text(
          'Mi Cine',
          style: TextStyle(color: _whiteColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: viewModel.isLoading
                ? null
                : () async {
                    await viewModel.signOut();
                  },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.movie_creation_outlined,
                  size: 90,
                  color: _primaryColor,
                ),

                const SizedBox(height: 24),

                Text(
                  'Bienvenido, ${user?.name ?? 'Usuario'}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: _textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  user?.email ?? '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _textColor, fontSize: 16),
                ),

                const SizedBox(height: 24),

                const Icon(
                  Icons.check_circle_outline,
                  color: _successColor,
                  size: 40,
                ),

                const SizedBox(height: 8),

                const Text(
                  'Sesión iniciada correctamente',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _textColor),
                ),

                const SizedBox(height: 32),

                FilledButton.icon(
                  onPressed: viewModel.isLoading
                      ? null
                      : () => context.push('/peliculas'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: _whiteColor,
                    minimumSize: const Size(200, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ), 
                  icon: const Icon(Icons.movie),
                  label: const Text('Catálogo de películas'),
                ),

                const SizedBox(height: 24),

                if (viewModel.isLoading) const CircularProgressIndicator(color: _primaryColor,),

                if (viewModel.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    viewModel.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _primaryColor),
                  ),
                ],

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: viewModel.isLoading
                      ? null
                      : () async {
                          await viewModel.signOut();
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: _whiteColor,
                    minimumSize: const Size(200, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
