
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_view_model.dart';

import '../../registros/data/datasources/historial_remote_datasource.dart';
import '../../registros/data/datasources/registro_remote_datasource.dart';
import '../../registros/data/repositories/registro_repository_impl.dart';
import '../../registros/domain/entities/historial_pelicula.dart';
import '../../registros/domain/entities/registro.dart';
import '../../registros/presentation/viewmodels/historial_viewmodel.dart';

class AuthHomeScreen extends StatelessWidget {
  const AuthHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HistorialViewModel>(
      create: (_) {
        final cliente = Supabase.instance.client;

        return HistorialViewModel(
          HistorialRemoteDatasource(cliente),
          repository: RegistroRepositoryImpl(
            RegistroRemoteDataSource(cliente),
          ),
        )..cargarHistorial();
      },
      child: const _InicioContenido(),
    );
  }
}

class _InicioContenido extends StatelessWidget {
  const _InicioContenido();

  static const Color _rojo = Color(0xFFB3262D);
  static const Color _rosa = Color(0xFFFFB3B5);
  static const Color _dorado = Color(0xFFD6A32B);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final historial = context.watch<HistorialViewModel>();

    final tema = Theme.of(context);
    final oscuro = tema.brightness == Brightness.dark;

    final principal = oscuro ? _rosa : _rojo;
    final fondo = oscuro
        ? const Color(0xFF121212)
        : const Color(0xFFF5F5F5);
    final tarjeta = oscuro
        ? const Color(0xFF202020)
        : Colors.white;
    final texto = oscuro
        ? Colors.white
        : const Color(0xFF202020);
    final secundario = oscuro
        ? const Color(0xFFBDBDBD)
        : const Color(0xFF666666);

    final registros = historial.peliculas;

    final total = registros.length;
    final vistas = registros
        .where((p) => p.estado == EstadoRegistro.vista)
        .length;
    final pendientes = registros
        .where((p) => p.estado == EstadoRegistro.pendiente)
        .length;

    final cargando =
        historial.estado == EstadoHistorial.inicial ||
        historial.estado == EstadoHistorial.cargando;

    final error =
        historial.estado == EstadoHistorial.error;

    final nombre = auth.user?.name ?? 'Usuario';

    final recientes = registros.take(3).toList();

    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: tarjeta,
        foregroundColor: principal,
        surfaceTintColor: Colors.transparent,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.movie_creation_outlined),
            SizedBox(width: 8),
            Text(
              'Mi Cine',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar inicio',
            onPressed: cargando
                ? null
                : () => context
                    .read<HistorialViewModel>()
                    .cargarHistorial(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context
            .read<HistorialViewModel>()
            .cargarHistorial(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              '¡Bienvenido a Mi Cine!',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: principal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              nombre,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: texto,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Organiza tus películas vistas y pendientes.',
              style: TextStyle(
                fontSize: 14,
                color: secundario,
              ),
            ),

            const SizedBox(height: 28),

            Text(
              'Resumen de mis películas',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: texto,
              ),
            ),
            const SizedBox(height: 14),

            if (cargando)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: CircularProgressIndicator(
                    color: principal,
                  ),
                ),
              )
            else if (error)
              Card(
                color: tarjeta,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: principal,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        historial.mensajeError ??
                            'No se pudieron cargar los registros.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: texto),
                      ),
                      TextButton.icon(
                        onPressed: () => context
                            .read<HistorialViewModel>()
                            .cargarHistorial(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: _tarjetaEstadistica(
                      icono: Icons.movie_outlined,
                      titulo: 'Registradas',
                      cantidad: total,
                      tarjeta: tarjeta,
                      principal: principal,
                      texto: texto,
                      secundario: secundario,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _tarjetaEstadistica(
                      icono: Icons.check_circle_outline,
                      titulo: 'Vistas',
                      cantidad: vistas,
                      tarjeta: tarjeta,
                      principal: principal,
                      texto: texto,
                      secundario: secundario,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _tarjetaEstadistica(
                      icono: Icons.schedule,
                      titulo: 'Pendientes',
                      cantidad: pendientes,
                      tarjeta: tarjeta,
                      principal: principal,
                      texto: texto,
                      secundario: secundario,
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 30),

            Text(
              '¿Qué deseas hacer?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: texto,
              ),
            ),
            const SizedBox(height: 14),

            FilledButton.icon(
              onPressed: () => context.go('/registro-nuevo'),
              style: FilledButton.styleFrom(
                backgroundColor: _rojo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 16,
                ),
              ),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Agregar película'),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: () => context.go('/historial'),
              style: OutlinedButton.styleFrom(
                foregroundColor: principal,
                side: BorderSide(color: principal),
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 16,
                ),
              ),
              icon: const Icon(Icons.history),
              label: const Text('Ver mi historial'),
            ),

            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  child: Text(
                    'Actividad reciente',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: texto,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/historial'),
                  style: TextButton.styleFrom(
                    foregroundColor: principal,
                  ),
                  child: const Text('Ver todas'),
                ),
              ],
            ),

            const SizedBox(height: 10),

            if (cargando)
              Text(
                'Cargando actividad...',
                style: TextStyle(color: secundario),
              )
            else if (error)
              Text(
                'No se pudo cargar la actividad reciente.',
                style: TextStyle(color: secundario),
              )
            else if (recientes.isEmpty)
              Card(
                color: tarjeta,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.movie_filter_outlined,
                        color: principal,
                        size: 42,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Todavía no tienes películas registradas.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: texto),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Agrega tu primera película para comenzar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: secundario),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...recientes.map(
                (pelicula) => _tarjetaReciente(
                  pelicula: pelicula,
                  tarjeta: tarjeta,
                  texto: texto,
                  secundario: secundario,
                  principal: principal,
                ),
              ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaEstadistica({
    required IconData icono,
    required String titulo,
    required int cantidad,
    required Color tarjeta,
    required Color principal,
    required Color texto,
    required Color secundario,
  }) {
    return Card(
      color: tarjeta,
      margin: EdgeInsets.zero,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 6,
        ),
        child: Column(
          children: [
            Icon(icono, color: principal, size: 28),
            const SizedBox(height: 10),
            Text(
              '$cantidad',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: texto,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: secundario,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaReciente({
    required HistorialPelicula pelicula,
    required Color tarjeta,
    required Color texto,
    required Color secundario,
    required Color principal,
  }) {
    final vista = pelicula.estado == EstadoRegistro.vista;

    return Card(
      color: tarjeta,
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.local_movies_outlined,
              color: principal,
              size: 30,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pelicula.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: texto,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${pelicula.generoNombre} · '
                    '${vista ? 'Vista' : 'Pendiente'}',
                    style: TextStyle(
                      fontSize: 13,
                      color: secundario,
                    ),
                  ),
                ],
              ),
            ),
            if (vista && pelicula.calificacion != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: _dorado,
                    size: 20,
                  ),
                  Text(
                    '${pelicula.calificacion}',
                    style: TextStyle(color: texto),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
