import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository;

  late final StreamSubscription<AuthUser?> _authSubscription;

  AuthUser? _user;
  bool _isLoading = false;
  bool _requiresEmailConfirmation = false;
  String? _errorMessage;
  bool _disposed = false;

  AuthViewModel(this._repository) {
    _user = _repository.currentUser;

    _authSubscription = _repository.authStateChanges.listen(
      (user) {
        _user = user;
        if (user != null) {
          _requiresEmailConfirmation = false;
        }
        _notify();
      },
      onError: (Object error) {
        _errorMessage = 'No se pudo actualizar la sesión.';
        _notify();
      },
    );
  }

  AuthUser? get user => _user;

  bool get isAuthenticated => _user != null;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get requiresEmailConfirmation =>
      _requiresEmailConfirmation;

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _execute(() async {
      _user = await _repository.signIn(
        email: email,
        password: password,
      );

      _requiresEmailConfirmation = false;
    });
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return _execute(() async {
      _user = await _repository.signUp(
        name: name,
        email: email,
        password: password,
      );

      _requiresEmailConfirmation = _user == null;
    });
  }

  Future<bool> signOut() async {
    return _execute(() async {
      await _repository.signOut();

      _user = null;
      _requiresEmailConfirmation = false;
    });
  }

  Future<bool> _execute(
    Future<void> Function() operation,
  ) async {
    if (_isLoading || _disposed) return false;

    _isLoading = true;
    _errorMessage = null;
    _requiresEmailConfirmation = false;
    _notify();

    try {
      await operation();
      return true;
    } on AppFailure catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Ocurrió un error inesperado.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _authSubscription.cancel();
    super.dispose();
  }
}