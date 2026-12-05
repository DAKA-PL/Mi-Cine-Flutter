import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/presentation/auth_view_model.dart';
import '../viewmodels/ajustes_view_model.dart';

class AjustesScreen extends StatelessWidget {
  const AjustesScreen({super.key});

  static const Color _rojo = Color(0xFFB3262D);
  static const Color _blanco = Color(0xFFFFFFFF);
  static const Color _grisClaro = Color(0xFFF5F5F5);
  static const Color _negro = Color(0xFF000000);

  bool _modoOscuro(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  Color _colorPrincipal(BuildContext context) {
    return _modoOscuro(context) ? const Color(0xFFFFB3B5) : _rojo;
  }

  Color _colorFondo(BuildContext context) {
    return _modoOscuro(context) ? const Color(0xFF121212) : _grisClaro;
  }

  Color _colorTarjeta(BuildContext context) {
    return _modoOscuro(context) ? const Color(0xFF202020) : _blanco;
  }

  Color _colorTexto(BuildContext context) {
    return _modoOscuro(context) ? _blanco : _negro;
  }

  Color _colorSecundario(BuildContext context) {
    return _modoOscuro(context)
        ? const Color(0xFFBDBDBD)
        : const Color(0xFF666666);
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _colorTarjeta(dialogContext),
        surfaceTintColor: Colors.transparent,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),

        title: Text(
          'Cerrar sesión',
          style: TextStyle(
            color: _colorPrincipal(dialogContext),
            fontWeight: FontWeight.w600,
          ),
        ),

        content: Text(
          '¿Estás seguro de que deseas cerrar sesión?',
          style: TextStyle(color: _colorTexto(dialogContext)),
        ),

        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: _colorPrincipal(dialogContext),
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop(false);
            },
            child: const Text('Cancelar'),
          ),

          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _rojo,
              foregroundColor: _blanco,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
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

  Widget _tituloSeccion(BuildContext context, String titulo) {
    return Text(
      titulo,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: _colorTexto(context),
      ),
    );
  }

  Widget _tarjeta(BuildContext context, Widget contenido) {
    return Card(
      color: _colorTarjeta(context),
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      margin: EdgeInsets.zero,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

      clipBehavior: Clip.antiAlias,
      child: contenido,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ajustes = context.watch<AjustesViewModel>();
    final auth = context.watch<AuthViewModel>();
    final usuario = auth.user;

    final ocupado = ajustes.isLoading || ajustes.isSaving;

    final puedeCerrarSesion = !auth.isLoading && auth.isAuthenticated;

    return Scaffold(
      backgroundColor: _colorFondo(context),

      appBar: AppBar(
        backgroundColor: _colorTarjeta(context),
        foregroundColor: _colorPrincipal(context),
        surfaceTintColor: Colors.transparent,
        elevation: 0,

        title: const Text(
          'Ajustes',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),

          children: [
            _tituloSeccion(context, 'Mi cuenta'),

            const SizedBox(height: 12),

            _tarjeta(
              context,

              ListTile(
                contentPadding: const EdgeInsets.all(16),

                leading: CircleAvatar(
                  radius: 28,

                  backgroundColor: _modoOscuro(context)
                      ? const Color(0xFF492329)
                      : const Color(0xFFFDEBEC),

                  child: Icon(
                    Icons.person_outline,
                    color: _colorPrincipal(context),
                    size: 30,
                  ),
                ),

                title: Text(
                  usuario?.name ?? 'Usuario',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: _colorTexto(context),
                  ),
                ),

                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),

                  child: Text(
                    usuario?.email ?? 'Sin sesión activa',
                    style: TextStyle(
                      fontSize: 14,
                      color: _colorSecundario(context),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            _tituloSeccion(context, 'Apariencia'),

            const SizedBox(height: 12),

            _tarjeta(
              context,

              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),

                secondary: Icon(
                  ajustes.modoOscuro
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  color: _colorPrincipal(context),
                  size: 28,
                ),

                title: Text(
                  'Modo oscuro',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _colorTexto(context),
                  ),
                ),

                subtitle: Text(
                  ajustes.modoOscuro ? 'Activado' : 'Desactivado',
                  style: TextStyle(color: _colorSecundario(context)),
                ),

                activeThumbColor: _blanco,
                activeTrackColor: _rojo,

                value: ajustes.modoOscuro,

                onChanged: ocupado
                    ? null
                    : (valor) async {
                        await ajustes.cambiarModoOscuro(valor);
                      },
              ),
            ),

            if (ocupado) ...[
              const SizedBox(height: 8),

              LinearProgressIndicator(color: _colorPrincipal(context)),
            ],

            if (ajustes.errorMessage != null) ...[
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(12),

                decoration: BoxDecoration(
                  color: _modoOscuro(context)
                      ? const Color(0xFF492329)
                      : const Color(0xFFFDEBEC),

                  borderRadius: BorderRadius.circular(12),
                ),

                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Icon(Icons.error_outline, color: _colorPrincipal(context)),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        ajustes.errorMessage!,
                        style: TextStyle(color: _colorPrincipal(context)),
                      ),
                    ),
                  ],
                ),
              ),

              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: _colorPrincipal(context),
                ),

                onPressed: ocupado ? null : () => ajustes.cargarPreferencias(),

                child: const Text('Recargar preferencias'),
              ),
            ],

            const SizedBox(height: 28),

            _tituloSeccion(context, 'Sesión'),

            const SizedBox(height: 12),

            _tarjeta(
              context,

              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),

                leading: Icon(
                  Icons.logout,
                  size: 28,
                  color: puedeCerrarSesion
                      ? _colorPrincipal(context)
                      : Theme.of(context).disabledColor,
                ),

                title: Text(
                  'Cerrar sesión',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: puedeCerrarSesion
                        ? _colorPrincipal(context)
                        : Theme.of(context).disabledColor,
                  ),
                ),

                trailing: Icon(
                  Icons.chevron_right,
                  color: puedeCerrarSesion
                      ? _colorPrincipal(context)
                      : Theme.of(context).disabledColor,
                ),

                enabled: puedeCerrarSesion,

                onTap: puedeCerrarSesion ? () => _cerrarSesion(context) : null,
              ),
            ),

            if (auth.isLoading) ...[
              const SizedBox(height: 8),

              LinearProgressIndicator(color: _colorPrincipal(context)),
            ],

            const SizedBox(height: 40),

            Icon(
              Icons.movie_creation_outlined,
              size: 54,
              color: _colorPrincipal(context),
            ),

            const SizedBox(height: 12),

            Text(
              'Mi Cine',
              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _colorPrincipal(context),
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Versión 1.0.0',
              textAlign: TextAlign.center,

              style: TextStyle(fontSize: 14, color: _colorSecundario(context)),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
