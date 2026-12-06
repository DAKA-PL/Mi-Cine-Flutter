import 'package:flutter/foundation.dart';

import '../../domain/entities/genero.dart';
import '../../domain/exceptions/genero_exception.dart';
import '../../domain/repositories/genero_repository.dart';

class GeneroViewModel extends ChangeNotifier {
  final GeneroRepository _repository;

  GeneroViewModel(this._repository);

  List<Genero> _generos = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  List<Genero> get generos => List.unmodifiable(_generos);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  bool get isEmpty =>
      !_isLoading && !_isSaving && _errorMessage == null && _generos.isEmpty;

  Future<void> cargarGeneros() async {
    if (_isLoading || _isSaving) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _generos = await _repository.obtenerGeneros();
    } on GeneroException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar los géneros.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _ejecutarOperacion(Future<void> Function() operacion) async {
    if (_isLoading || _isSaving) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await operacion();
      _ordenarGeneros();
      return true;
    } on GeneroException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo completar la operación.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void _ordenarGeneros() {
    _generos.sort(
      (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
    );
  }

  Future<bool> crearGenero({required String nombre, String? descripcion}) {
    return _ejecutarOperacion(() async {
      final genero = await _repository.crearGenero(
        nombre: nombre,
        descripcion: descripcion,
      );

      _generos = [..._generos, genero];
    });
  }

  Future<bool> actualizarGenero({
    required String id,
    required String nombre,
    String? descripcion,
  }) {
    return _ejecutarOperacion(() async {
      final actualizado = await _repository.actualizarGenero(
        id: id,
        nombre: nombre,
        descripcion: descripcion,
      );

      _generos = _generos.map((genero) {
        return genero.id == id ? actualizado : genero;
      }).toList();
    });
  }

  Future<bool> eliminarGenero(String id) {
    return _ejecutarOperacion(() async {
      await _repository.eliminarGenero(id);

      _generos = _generos.where((genero) => genero.id != id).toList();
    });
  }

  void limpiarError() {
    _errorMessage = null;
    notifyListeners();
  }
}
