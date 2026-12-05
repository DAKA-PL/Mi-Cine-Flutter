

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/registro_genero_datasource.dart';
import '../../data/datasources/registro_pelicula_datasource.dart';
import '../../data/datasources/registro_remote_datasource.dart';
import '../../data/repositories/registro_repository_impl.dart';

import '../../domain/entities/registro.dart';

import '../services/guardar_pelicula_registro_service.dart';
import '../widgets/agregar_genero_dialog.dart';
import '../widgets/registro_opcion.dart';

import 'form_registro_view.dart';

class RegistroGenerosConector extends StatefulWidget {
  const RegistroGenerosConector({
    super.key,
  });

  @override
  State<RegistroGenerosConector> createState() =>
      _RegistroGenerosConectorState();
}

class _RegistroGenerosConectorState
    extends State<RegistroGenerosConector> {
  static const Color rojoPrincipal = Color(0xFFB3262D);

  late final RegistroGeneroDatasource _datasource;

  late final GuardarPeliculaRegistroService _guardadoService;

  List<RegistroOpcion> _generos = [];

  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    // Cliente compartido de Supabase.
    final cliente = Supabase.instance.client;

    // Conexión para consultar y agregar géneros.
    _datasource = RegistroGeneroDatasource(cliente);

    // Servicio para guardar películas y registros.
    _guardadoService = GuardarPeliculaRegistroService(
      peliculas: RegistroPeliculaDatasource(cliente),
      registros: RegistroRepositoryImpl(
        RegistroRemoteDataSource(cliente),
      ),
    );

    // Cargar los géneros al abrir la pantalla.
    _cargarGeneros();
  }

  // Obtener los géneros existentes en Supabase.
  Future<void> _cargarGeneros() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final resultado = await _datasource.obtenerGeneros();

      if (!mounted) return;

      setState(() {
        _generos = resultado;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'No se pudieron cargar los géneros.';
        _cargando = false;
      });
    }
  }

  // Abrir la ventana para agregar un género.
  Future<RegistroOpcion?> _abrirAgregarGenero() async {
    RegistroOpcion? generoCreado;

    final resultado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AgregarGeneroDialog(
          onGuardar: (nombre) async {
            // Guardar el género realmente en Supabase.
            generoCreado = await _datasource.agregarGenero(
              nombre,
            );
          },
        );
      },
    );

    if (!mounted) return null;

    if (resultado == true && generoCreado != null) {
      // Actualizar la lista de géneros.
      setState(() {
        final existe = _generos.any(
          (genero) => genero.id == generoCreado!.id,
        );

        if (!existe) {
          _generos.add(generoCreado!);
        }

        _generos.sort(
          (a, b) => a.nombre.compareTo(b.nombre),
        );
      });

      // El formulario seleccionará automáticamente
      // el género nuevo cuando lo reciba.
      return generoCreado;
    }

    return null;
  }

  // Guardar película y registro en Supabase.
  Future<bool> _guardarPelicula({
    required String titulo,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    return _guardadoService.guardar(
      titulo: titulo,
      generoId: generoId,
      estado: estado,
      calificacion: calificacion,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Pantalla de carga.
    if (_cargando) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        body: Center(
          child: CircularProgressIndicator(
            color: rojoPrincipal,
          ),
        ),
      );
    }

    // Pantalla de error.
    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: rojoPrincipal,
          title: const Text('Mi Cine'),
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
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _cargarGeneros,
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

    // Formulario conectado a los servicios.
    return FormRegistroView(
      generos: _generos,
      onAgregarGenero: _abrirAgregarGenero,
      onGuardar: _guardarPelicula,
    );
  }
}
