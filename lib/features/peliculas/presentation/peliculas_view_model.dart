import 'package:flutter/foundation.dart';

import '../domain/pelicula.dart';
import '../domain/pelicula_repository.dart';

enum PeliculasEstado { inicial, carga, datos, vacio, error }

class PeliculasViewModel extends ChangeNotifier {
  final PeliculaRepository _repository;

  PeliculasViewModel(this._repository);

  List<Pelicula> _peliculas = [];
  PeliculasEstado _estado = PeliculasEstado.inicial;
  String? _error;
  String _busqueda = '';
  bool _guardando = false;
  int _solicitud = 0;
  bool _disposed = false;

  List<Pelicula> get peliculas => List.unmodifiable(_peliculas);

  PeliculasEstado get estado => _estado;
  String? get error => _error;
  String get busqueda => _busqueda;
  bool get guardando => _guardando;

  void _notificar() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> cargarPeliculas() async {
    final solicitud = ++_solicitud;

    _estado = PeliculasEstado.carga;
    _error = null;
    _notificar();

    try {
      final resultado = _busqueda.isEmpty
          ? await _repository.obtenerPeliculas()
          : await _repository.buscarPeliculas(_busqueda);

      if (solicitud != _solicitud || _disposed) return;

      _peliculas = resultado;

      _estado = _peliculas.isEmpty
          ? PeliculasEstado.vacio
          : PeliculasEstado.datos;
    } catch (e) {
      if (solicitud != _solicitud || _disposed) return;

      _peliculas = [];
      _estado = PeliculasEstado.error;
      _error =
          'No se pudieron cargar las películas. '
          'Comprueba tu conexión e intenta nuevamente.';
    }

    _notificar();
  }

  Future<void> buscarPeliculas(String titulo) async {
    _busqueda = titulo.trim();
    await cargarPeliculas();
  }

  Future<void> reintentar() async {
    await cargarPeliculas();
  }

  Future<Pelicula> obtenerDetalle(String id) {
    return _repository.obtenerPeliculaPorId(id);
  }

  Future<bool> agregarPelicula(Pelicula pelicula) {
    return _ejecutar(() => _repository.agregarPelicula(pelicula));
  }

  Future<bool> editarPelicula(Pelicula pelicula) {
    return _ejecutar(() => _repository.editarPelicula(pelicula));
  }

  Future<bool> eliminarPelicula(String id) {
    return _ejecutar(() => _repository.eliminarPelicula(id));
  }

  Future<bool> _ejecutar(Future<void> Function() accion) async {
    if (_guardando) return false;

    _guardando = true;
    _error = null;
    _notificar();

    try {
      await accion();
      await cargarPeliculas();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _guardando = false;
      _notificar();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
