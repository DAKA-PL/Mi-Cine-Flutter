
import 'package:flutter/foundation.dart';

import '../../domain/entities/registro.dart';
import '../../domain/repositories/registro_repository.dart';
import '../../domain/usecases/validar_registro_usecase.dart';

enum EstadoCargaRegistro {
  inicial,
  cargando,
  datos,
  vacio,
  error,
}

class RegistroViewModel extends ChangeNotifier {
  final RegistroRepository _repository;
  final ValidarRegistroUseCase _validarRegistro;

  // Constructor con dependencias inyectadas.
  factory RegistroViewModel({
    required RegistroRepository repository,
    required ValidarRegistroUseCase validarRegistro,
  }) {
    return RegistroViewModel._(
      repository,
      validarRegistro,
    );
  }

  RegistroViewModel._(
    this._repository,
    this._validarRegistro,
  );

  EstadoCargaRegistro _estado = EstadoCargaRegistro.inicial;

  List<Registro> _registros = [];

  String? _mensajeError;

  bool _guardando = false;
  bool _disposed = false;

  // Datos que pueden consultar las pantallas.
  EstadoCargaRegistro get estado => _estado;

  List<Registro> get registros =>
      List.unmodifiable(_registros);

  String? get mensajeError => _mensajeError;

  bool get guardando => _guardando;

  // Consultar los registros del usuario en Supabase.
  Future<void> cargarRegistros() async {
    if (_disposed) return;

    _estado = EstadoCargaRegistro.cargando;
    _mensajeError = null;
    notifyListeners();

    try {
      final resultado =
          await _repository.obtenerRegistros();

      if (_disposed) return;

      _registros = resultado;

      _estado = resultado.isEmpty
          ? EstadoCargaRegistro.vacio
          : EstadoCargaRegistro.datos;
    } catch (_) {
      if (_disposed) return;

      _estado = EstadoCargaRegistro.error;

      _mensajeError =
          'No se pudieron cargar los registros. '
          'Intenta nuevamente.';
    }

    if (!_disposed) {
      notifyListeners();
    }
  }

  // Crear un registro nuevo.
  Future<bool> crearRegistro({
    required String peliculaId,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    if (_disposed || _guardando) return false;

    final error = _validarRegistro.validar(
      peliculaId: peliculaId,
      generoId: generoId,
      estado: estado,
      calificacion: calificacion,
    );

    if (error != null) {
      _mensajeError = error;
      notifyListeners();
      return false;
    }

    _guardando = true;
    _mensajeError = null;
    notifyListeners();

    try {
      await _repository.crearRegistro(
        peliculaId: peliculaId,
        generoId: generoId,
        estado: estado,
        calificacion: calificacion,
      );

      if (_disposed) return false;

      // La escritura terminó correctamente.
      // La recarga es una operación independiente.
      await cargarRegistros();

      return !_disposed;
    } catch (_) {
      if (_disposed) return false;

      _mensajeError =
          'No se pudo guardar el registro.';

      return false;
    } finally {
      if (!_disposed) {
        _guardando = false;
        notifyListeners();
      }
    }
  }

  // Actualizar un registro existente.
  Future<bool> actualizarRegistro({
    required String id,
    required String peliculaId,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    if (_disposed || _guardando) return false;

    final error = _validarRegistro.validar(
      peliculaId: peliculaId,
      generoId: generoId,
      estado: estado,
      calificacion: calificacion,
    );

    if (error != null) {
      _mensajeError = error;
      notifyListeners();
      return false;
    }

    if (id.trim().isEmpty) {
      _mensajeError =
          'No se encontró el registro que deseas editar.';
      notifyListeners();
      return false;
    }

    _guardando = true;
    _mensajeError = null;
    notifyListeners();

    try {
      await _repository.actualizarRegistro(
        id: id,
        peliculaId: peliculaId,
        generoId: generoId,
        estado: estado,
        calificacion: calificacion,
      );

      if (_disposed) return false;

      await cargarRegistros();

      return !_disposed;
    } catch (_) {
      if (_disposed) return false;

      _mensajeError =
          'No se pudo actualizar el registro.';

      return false;
    } finally {
      if (!_disposed) {
        _guardando = false;
        notifyListeners();
      }
    }
  }

  // Eliminar un registro del historial.
  Future<bool> eliminarRegistro(String id) async {
    if (_disposed || _guardando) return false;

    if (id.trim().isEmpty) {
      _mensajeError =
          'No se encontró el registro que deseas eliminar.';
      notifyListeners();
      return false;
    }

    _guardando = true;
    _mensajeError = null;
    notifyListeners();

    try {
      await _repository.eliminarRegistro(id);

      if (_disposed) return false;

      await cargarRegistros();

      return !_disposed;
    } catch (_) {
      if (_disposed) return false;

      _mensajeError =
          'No se pudo eliminar el registro.';

      return false;
    } finally {
      if (!_disposed) {
        _guardando = false;
        notifyListeners();
      }
    }
  }

  // Liberar recursos cuando se cierre el ViewModel.
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
