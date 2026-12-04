
import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../../core/errors/app_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client;

  SupabaseAuthRepository(this._client);

  AuthUser? _mapUser(User? user) {
    if (user == null) return null;

    final name = user.userMetadata?['name'];

    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      name: name is String ? name : null,
    );
  }

  @override
  AuthUser? get currentUser {
    return _mapUser(_client.auth.currentSession?.user);
  }

  @override
  Stream<AuthUser?> get authStateChanges {
    return _client.auth.onAuthStateChange.map(
      (event) => _mapUser(event.session?.user),
    );
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    return _execute(() async {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = _mapUser(response.session?.user);

      if (user == null) {
        throw const AuthFailure(
          'No se pudo iniciar sesión.',
        );
      }

      return user;
    });
  }

  @override
  Future<AuthUser?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return _execute(() async {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: 'micine://auth-callback',
        data: {
          'name': name.trim(),
        },
      );

      return _mapUser(response.session?.user);
    });
  }

  @override
  Future<void> signOut() async {
    await _execute(() async {
      await _client.auth.signOut(
        scope: SignOutScope.local,
      );
    });
  }

  Future<T> _execute<T>(
    Future<T> Function() operation,
  ) async {
    try {
      return await operation();
    } on AppFailure {
      rethrow;
    } on SocketException {
      throw const NetworkFailure();
    } on TimeoutException {
      throw const NetworkFailure(
        'La conexión tardó demasiado. Inténtalo nuevamente.',
      );
    } on AuthRetryableFetchException {
      throw const NetworkFailure(
        'No se pudo conectar con el servicio de autenticación.',
      );
    } on AuthException catch (error) {
      throw AuthFailure(_authMessage(error));
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }

  String _authMessage(AuthException error) {
    switch (error.code) {
      case 'invalid_credentials':
        return 'Correo electrónico o contraseña incorrectos.';

      case 'email_not_confirmed':
        return 'Debes confirmar tu correo electrónico.';

      case 'user_already_exists':
      case 'email_exists':
        return 'El correo electrónico ya está registrado.';

      case 'weak_password':
        return 'La contraseña no cumple los requisitos de seguridad.';

      case 'over_email_send_rate_limit':
      case 'over_request_rate_limit':
        return 'Demasiados intentos. Inténtalo más tarde.';

      default:
        return 'No se pudo completar la autenticación.';
    }
  }
}
