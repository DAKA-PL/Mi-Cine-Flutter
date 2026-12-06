import 'package:flutter/material.dart';

import '../../domain/repositories/ajustes_repository.dart';

class AjustesViewModel extends ChangeNotifier {
  final AjustesRepository _repository;

  AjustesViewModel(this._repository);

  bool _modoOscuro = false;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _disposed = false;
  String? _errorMessage;

  bool get modoOscuro => _modoOscuro;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  ThemeMode get themeMode => _modoOscuro ? ThemeMode.dark : ThemeMode.light;

  Future<void> cargarPreferencias() async {
    if (_isLoading || _isSaving || _disposed) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _modoOscuro = await _repository.obtenerModoOscuro();
    } catch (_) {
      _errorMessage = 'No se pudieron cargar las preferencias.';
    } finally {
      _isLoading = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<bool> cambiarModoOscuro(bool activado) async {
    if (_isLoading || _isSaving || _disposed) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.guardarModoOscuro(activado);

      _modoOscuro = activado;

      return true;
    } catch (_) {
      _errorMessage = 'No se pudo guardar la preferencia.';

      return false;
    } finally {
      _isSaving = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  void limpiarError() {
    if (_disposed) return;

    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
