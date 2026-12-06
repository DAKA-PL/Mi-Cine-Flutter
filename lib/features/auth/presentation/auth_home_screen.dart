import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'auth_view_model.dart';

class AuthHomeScreen extends StatelessWidget {
  const AuthHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final user = viewModel.user;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Cine'),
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
                Icon(
                  Icons.movie_creation_outlined,
                  size: 90,
                  color: theme.colorScheme.primary,
                ),

                const SizedBox(height: 24),

                Text(
                  'Bienvenido, ${user?.name ?? 'Usuario'}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),

                const SizedBox(height: 12),

                Text(user?.email ?? ''),

                const SizedBox(height: 24),

                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 40,
                ),

                const SizedBox(height: 8),

                const Text('Sesión iniciada correctamente'),

                const SizedBox(height: 32),

                FilledButton.icon(
                  onPressed: viewModel.isLoading
                      ? null
                      : () => context.push('/peliculas'),
                  icon: const Icon(Icons.movie),
                  label: const Text('Catálogo de películas'),
                ),

                const SizedBox(height: 24),

                if (viewModel.isLoading) const CircularProgressIndicator(),

                if (viewModel.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    viewModel.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: viewModel.isLoading
                      ? null
                      : () async {
                          await viewModel.signOut();
                        },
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
