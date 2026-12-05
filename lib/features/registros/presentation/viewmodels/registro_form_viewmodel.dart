
import 'package:flutter/foundation.dart';

import '../../data/datasources/registro_genero_datasource.dart';
import '../../domain/entities/registro.dart';
import '../services/guardar_pelicula_registro_service.dart';
import '../widgets/registro_opcion.dart';

class RegistroFormViewModel extends ChangeNotifier {
  final RegistroGeneroDatasource _generoDatasource;
  final GuardarPeliculaRegistroService _guardadoService;

  // Constructor con inyección de dependencias.
  factory RegistroFormViewModel({
    required RegistroGeneroDatasource generoDatasource,
    required GuardarPeliculaRegistroService guardadoService,
  }) {
    return RegistroFormViewModel._(
      generoDatasource,
      guardadoService,
    );
  }

  RegistroFormViewModel._(
    this._generoDatasource,
    this._guardadoService,
  );

  // Datos del formulario.
  List<RegistroOpcion> _generos = [];

  // Estados de carga.
  bool _cargando = false;
  bool _cargaInicialCompletada = false;
  bool _guardando = false;
  bool _agregandoGenero = false;
  bool _errorCargaGeneros = false;
  bool _disposed = false;

  String? _mensajeError;

  // Getters para la interfaz.
  List<RegistroOpcion> get generos =>
      List.unmodifiable(_generos);

  bool get cargando => _cargando;

  bool get cargaInicialCompletada =>
      _cargaInicialCompletada;

  bool get guardando => _guardando;

  bool get agregandoGenero => _agregandoGenero;

  bool get errorCargaGeneros => _errorCargaGeneros;

  String? get mensajeError => _mensajeError;

  // Consultar géneros existentes en Supabase.
  Future<void> cargarGeneros() async {
    if (_disposed || _cargando) return;

    _cargando = true;
    _errorCargaGeneros = false;
    _mensajeError = null;
    notifyListeners();

    try {
      final resultado =
          await _generoDatasource.obtenerGeneros();

      if (_disposed) return;

      _generos = List<RegistroOpcion>.from(resultado)
        ..sort(
          (a, b) => a.nombre.compareTo(b.nombre),
        );

      _errorCargaGeneros = false;
    } catch (_) {
      if (_disposed) return;

      _errorCargaGeneros = true;

      _mensajeError =
          'No se pudieron cargar los géneros. '
          'Comprueba tu conexión e intenta nuevamente.';
    } finally {
      if (!_disposed) {
        _cargando = false;
        _cargaInicialCompletada = true;
        notifyListeners();
      }
    }
  }

  // Agregar un nuevo género.
  Future<RegistroOpcion?> agregarGenero(
    String nombre,
  ) async {
    if (_disposed || _agregandoGenero) {
      return null;
    }

    final nombreLimpio = nombre.trim();

    if (nombreLimpio.isEmpty) {
      _mensajeError =
          'Debes escribir el nombre del género.';

      notifyListeners();

      throw ArgumentError(_mensajeError);
    }

    _agregandoGenero = true;
    _mensajeError = null;
    notifyListeners();

    try {
      final genero =
          await _generoDatasource.agregarGenero(
        nombreLimpio,
      );

      if (_disposed) return null;

      // Evitar géneros duplicados en la lista.
      final existe = _generos.any(
        (item) => item.id == genero.id,
      );

      if (!existe) {
        _generos = [..._generos, genero]
          ..sort(
            (a, b) => a.nombre.compareTo(b.nombre),
          );

        notifyListeners();
      }

      return genero;
    } catch (_) {
      if (!_disposed) {
        _mensajeError =
            'No se pudo agregar el género. '
            'Intenta nuevamente.';
      }

      rethrow;
    } finally {
      if (!_disposed) {
        _agregandoGenero = false;
        notifyListeners();
      }
    }
  }

  // Guardar película y registro mediante el servicio.
  Future<bool> guardarPelicula({
    required String titulo,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    if (_disposed || _guardando) {
      return false;
    }

    _guardando = true;
    _mensajeError = null;
    notifyListeners();

    try {
      // Reutilizar el servicio existente.
      final resultado = await _guardadoService.guardar(
        titulo: titulo,
        generoId: generoId,
        estado: estado,
        calificacion: calificacion,
      );

      if (_disposed) return false;

      if (!resultado) {
        _mensajeError =
            'No se pudo guardar el registro.';
      }

      return resultado;
    } on ArgumentError catch (error) {
      if (_disposed) return false;

      _mensajeError =
          error.message?.toString() ??
          'Revisa los datos del formulario.';

      return false;
    } catch (_) {
      if (_disposed) return false;

      _mensajeError =
          'No se pudo guardar la película. '
          'Comprueba tu conexión e intenta nuevamente.';

      return false;
    } finally {
      if (!_disposed) {
        _guardando = false;
        notifyListeners();
      }
    }
  }

  // Liberar recursos cuando se cierra el formulario.
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
