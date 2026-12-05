
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/registro_genero_datasource.dart';
import '../../data/datasources/registro_pelicula_datasource.dart';
import '../../data/datasources/registro_remote_datasource.dart';
import '../../data/repositories/registro_repository_impl.dart';
import '../../domain/entities/registro.dart';

import '../services/guardar_pelicula_registro_service.dart';
import '../viewmodels/registro_form_viewmodel.dart';
import '../widgets/agregar_genero_dialog.dart';
import '../widgets/registro_opcion.dart';

import 'form_registro_view.dart';

class RegistroGenerosConector extends StatelessWidget {
  const RegistroGenerosConector({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Crear las dependencias del ViewModel.
    return ChangeNotifierProvider(
      create: (_) {
        final cliente = Supabase.instance.client;

        // Servicio que registra películas.
        final servicio = GuardarPeliculaRegistroService(
          peliculas: RegistroPeliculaDatasource(
            cliente,
          ),
          registros: RegistroRepositoryImpl(
            RegistroRemoteDataSource(cliente),
          ),
        );

        // ViewModel del formulario.
        return RegistroFormViewModel(
          generoDatasource: RegistroGeneroDatasource(
            cliente,
          ),
          guardadoService: servicio,
        )..cargarGeneros();
      },
      child: const _RegistroFormularioContenido(),
    );
  }
}

// Contenido de presentación conectado al ViewModel.
class _RegistroFormularioContenido
    extends StatefulWidget {
  const _RegistroFormularioContenido();

  @override
  State<_RegistroFormularioContenido> createState() =>
      _RegistroFormularioContenidoState();
}

class _RegistroFormularioContenidoState
    extends State<_RegistroFormularioContenido> {
  static const Color rojoPrincipal = Color(0xFFB3262D);
  static const Color fondo = Color(0xFFF5F5F5);

  // Mostrar mensajes de error sin cerrar el formulario.
  void _mostrarError(String mensaje) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
        backgroundColor: rojoPrincipal,
      ),
    );
  }

  // Abrir el diálogo para agregar un género.
  Future<RegistroOpcion?> _abrirAgregarGenero() async {
    final viewModel =
        context.read<RegistroFormViewModel>();

    RegistroOpcion? generoCreado;

    final resultado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AgregarGeneroDialog(
          onGuardar: (nombre) async {
            // Guardar a través del ViewModel.
            generoCreado =
                await viewModel.agregarGenero(nombre);
          },
        );
      },
    );

    if (!mounted) return null;

    if (resultado == true && generoCreado != null) {
      // El formulario recibirá el género creado
      // y podrá seleccionarlo automáticamente.
      return generoCreado;
    }

    return null;
  }

  // Guardar una película y su registro.
  Future<bool> _guardarPelicula({
    required String titulo,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    final viewModel =
        context.read<RegistroFormViewModel>();

    final guardado = await viewModel.guardarPelicula(
      titulo: titulo,
      generoId: generoId,
      estado: estado,
      calificacion: calificacion,
    );

    if (!mounted) return false;

    if (!guardado) {
      _mostrarError(
        viewModel.mensajeError ??
            'No se pudo guardar la película.',
      );
    }

    return guardado;
  }

  // Pantalla que aparece si falla la carga de géneros.
  Widget _pantallaError(
    RegistroFormViewModel viewModel,
  ) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: rojoPrincipal,
        title: const Text(
          'Mi Cine',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: rojoPrincipal,
                size: 48,
              ),

              const SizedBox(height: 12),

              const Text(
                'Error al cargar géneros',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                viewModel.mensajeError ??
                    'No se pudieron cargar los géneros.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 18),

              FilledButton.icon(
                onPressed: viewModel.cargando
                    ? null
                    : viewModel.cargarGeneros,
                style: FilledButton.styleFrom(
                  backgroundColor: rojoPrincipal,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Escuchar los cambios del ViewModel.
    final viewModel =
        context.watch<RegistroFormViewModel>();

    // Esperar la primera consulta de géneros.
    if (!viewModel.cargaInicialCompletada ||
        viewModel.cargando) {
      return const Scaffold(
        backgroundColor: fondo,
        body: Center(
          child: CircularProgressIndicator(
            color: rojoPrincipal,
          ),
        ),
      );
    }

    // Mostrar error solo si falló la consulta
    // de géneros, no por una validación de guardado.
    if (viewModel.errorCargaGeneros) {
      return _pantallaError(viewModel);
    }

    // Formulario original conectado al ViewModel.
    return FormRegistroView(
      generos: viewModel.generos,
      onAgregarGenero: _abrirAgregarGenero,
      onGuardar: _guardarPelicula,
    );
  }
}
