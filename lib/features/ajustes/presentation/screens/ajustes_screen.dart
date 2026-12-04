import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/presentation/auth_view_model.dart';
import '../viewmodels/ajustes_view_model.dart';

class AjustesScreen extends StatelessWidget {
  const AjustesScreen({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(false);
            },
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(true);
            },
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (!context.mounted || confirmado != true) return;

    final authViewModel = context.read<AuthViewModel>();

    final resultado = await authViewModel.signOut();

    if (!context.mounted) return;

    if (!resultado) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authViewModel.errorMessage ?? 'No se pudo cerrar sesión.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ajustes = context.watch<AjustesViewModel>();
    final auth = context.watch<AuthViewModel>();
    final usuario = auth.user;
    final theme = Theme.of(context);

    final ocupado = ajustes.isLoading || ajustes.isSaving;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Mi cuenta', style: theme.textTheme.titleMedium),

            const SizedBox(height: 8),

            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(usuario?.name ?? 'Usuario'),
                subtitle: Text(usuario?.email ?? 'Sin sesión activa'),
              ),
            ),

            const SizedBox(height: 24),

            Text('Apariencia', style: theme.textTheme.titleMedium),

            const SizedBox(height: 8),

            Card(
              child: SwitchListTile(
                secondary: Icon(
                  ajustes.modoOscuro
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                ),
                title: const Text('Modo oscuro'),
                subtitle: Text(ajustes.modoOscuro ? 'Activado' : 'Desactivado'),
                value: ajustes.modoOscuro,
                onChanged: ocupado
                    ? null
                    : (valor) async {
                        await ajustes.cambiarModoOscuro(valor);
                      },
              ),
            ),

            if (ocupado) const LinearProgressIndicator(),

            if (ajustes.errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                ajustes.errorMessage!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
              TextButton(
                onPressed: ocupado ? null : () => ajustes.cargarPreferencias(),
                child: const Text('Recargar preferencias'),
              ),
            ],

            const SizedBox(height: 24),

            Text('Sesión', style: theme.textTheme.titleMedium),

            const SizedBox(height: 8),

            Card(
              child: ListTile(
                leading: Icon(Icons.logout, color: theme.colorScheme.error),
                title: Text(
                  'Cerrar sesión',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                enabled: !auth.isLoading && auth.isAuthenticated,
                onTap: auth.isLoading || !auth.isAuthenticated
                    ? null
                    : () => _cerrarSesion(context),
              ),
            ),

            if (auth.isLoading) const LinearProgressIndicator(),

            const SizedBox(height: 32),

            Icon(
              Icons.movie_creation_outlined,
              size: 48,
              color: theme.colorScheme.primary,
            ),

            const SizedBox(height: 8),

            Text(
              'Mi Cine',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),

            const Text('Versión 1.0.0', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
