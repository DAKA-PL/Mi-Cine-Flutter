
import 'package:flutter/foundation.dart';

import '../../data/datasources/historial_remote_datasource.dart';
import '../../domain/entities/historial_pelicula.dart';
import '../../domain/entities/registro.dart';
import '../../domain/repositories/registro_repository.dart';

enum EstadoHistorial {
  inicial,
  cargando,
  datos,
  vacio,
  error,
}

class HistorialViewModel extends ChangeNotifier {
  final HistorialRemoteDatasource _datasource;
  final RegistroRepository _repository;

  HistorialViewModel(
    this._datasource, {
    required this._repository,
  });

  EstadoHistorial _estado = EstadoHistorial.inicial;
  List<HistorialPelicula> _peliculas = [];
  String? _mensajeError;

  bool _eliminando = false;
  bool _actualizando = false;
  bool _disposed = false;

  EstadoHistorial get estado => _estado;

  List<HistorialPelicula> get peliculas =>
      List.unmodifiable(_peliculas);

  String? get mensajeError => _mensajeError;

  bool get cargando =>
      _estado == EstadoHistorial.cargando;

  bool get eliminando => _eliminando;

  bool get actualizando => _actualizando;

  // Consultar los datos del historial.
  Future<void> cargarHistorial() async {
    if (_disposed) return;

    _estado = EstadoHistorial.cargando;
    _mensajeError = null;
    notifyListeners();

    try {
      final resultado =
          await _datasource.obtenerHistorial();

      if (_disposed) return;

      _peliculas = resultado;

      _estado = resultado.isEmpty
          ? EstadoHistorial.vacio
          : EstadoHistorial.datos;
    } catch (_) {
      if (_disposed) return;

      _estado = EstadoHistorial.error;
      _mensajeError =
          'No se pudo cargar el historial.';
    }

    if (!_disposed) {
      notifyListeners();
    }
  }

  // Filtrar por estado.
  List<HistorialPelicula> filtrarPorEstado(
    String filtro,
  ) {
    if (filtro == 'vista') {
      return _peliculas
          .where(
            (p) => p.estado == EstadoRegistro.vista,
          )
          .toList();
    }

    if (filtro == 'pendiente') {
      return _peliculas
          .where(
            (p) => p.estado == EstadoRegistro.pendiente,
          )
          .toList();
    }

    return List.unmodifiable(_peliculas);
  }

  Future<void> actualizarHistorial() async {
    await cargarHistorial();
  }

  // EDITAR: coordina la actualización del registro.
  Future<bool> actualizarRegistro({
    required String id,
    required String peliculaId,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    if (_disposed || _actualizando || _eliminando) {
      return false;
    }

    if (id.trim().isEmpty ||
        peliculaId.trim().isEmpty ||
        generoId.trim().isEmpty) {
      _mensajeError = 'Los datos del registro no son válidos.';
      notifyListeners();
      return false;
    }

    if (estado == EstadoRegistro.vista &&
        (calificacion == null ||
            calificacion < 1 ||
            calificacion > 5)) {
      _mensajeError =
          'Selecciona entre 1 y 5 estrellas.';
      notifyListeners();
      return false;
    }

    final calificacionFinal =
        estado == EstadoRegistro.vista
            ? calificacion
            : null;

    _actualizando = true;
    _mensajeError = null;
    notifyListeners();

    try {
      await _repository.actualizarRegistro(
        id: id,
        peliculaId: peliculaId,
        generoId: generoId,
        estado: estado,
        calificacion: calificacionFinal,
      );

      // Volver a consultar para verificar los cambios.
      final resultado =
          await _datasource.obtenerHistorial();

      if (_disposed) return false;

      _peliculas = resultado;

      _estado = resultado.isEmpty
          ? EstadoHistorial.vacio
          : EstadoHistorial.datos;

      // Buscar el mismo registro actualizado.
      final encontrado = resultado.where(
        (registro) => registro.registroId == id,
      );

      if (encontrado.isEmpty) {
        _mensajeError =
            'No se encontró el registro actualizado.';
        return false;
      }

      final registro = encontrado.first;

      final actualizadoCorrectamente =
          registro.peliculaId == peliculaId &&
          registro.generoId == generoId &&
          registro.estado == estado &&
          registro.calificacion == calificacionFinal;

      if (!actualizadoCorrectamente) {
        _mensajeError =
            'Los cambios no se reflejaron en el historial. '
            'Revisa los permisos de Supabase.';
        return false;
      }

      return true;
    } catch (_) {
      if (_disposed) return false;

      _mensajeError =
          'No se pudo actualizar o verificar el registro.';
      return false;
    } finally {
      if (!_disposed) {
        _actualizando = false;
        notifyListeners();
      }
    }
  }

  // ELIMINAR: conserva la funcionalidad anterior.
  Future<bool> eliminarRegistro(String id) async {
    if (_disposed || _eliminando || _actualizando) {
      return false;
    }

    if (id.trim().isEmpty) {
      _mensajeError = 'El registro no es válido.';
      notifyListeners();
      return false;
    }

    _eliminando = true;
    _mensajeError = null;
    notifyListeners();

    try {
      await _repository.eliminarRegistro(id);

      final resultado =
          await _datasource.obtenerHistorial();

      if (_disposed) return false;

      _peliculas = resultado;

      _estado = resultado.isEmpty
          ? EstadoHistorial.vacio
          : EstadoHistorial.datos;

      final sigueExistiendo = resultado.any(
        (registro) => registro.registroId == id,
      );

      if (sigueExistiendo) {
        _mensajeError =
            'El registro sigue apareciendo. '
            'Verifica los permisos de Supabase.';
        return false;
      }

      return true;
    } catch (_) {
      if (_disposed) return false;

      _mensajeError =
          'No se pudo completar o verificar '
          'la eliminación del registro.';
      return false;
    } finally {
      if (!_disposed) {
        _eliminando = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
