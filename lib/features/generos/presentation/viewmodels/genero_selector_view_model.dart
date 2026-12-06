import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/genero.dart';
import '../../domain/repositories/genero_repository.dart';

class GeneroSelectorViewModel extends ChangeNotifier {
  final GeneroRepository _repository;

  GeneroSelectorViewModel(this._repository);

  List<Genero> _generos = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  List<Genero> get generos => List.unmodifiable(_generos);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get isEmpty => !_isLoading && _errorMessage == null && _generos.isEmpty;

  Future<void> cargarCatalogo() async {
    if (_isLoading || _disposed) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _generos = await _repository.obtenerCatalogoGeneros();
    } on AppFailure catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'No se pudo cargar el catálogo de géneros.';
    } finally {
      _isLoading = false;

      if (!_disposed) {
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
