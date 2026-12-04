import 'package:flutter_test/flutter_test.dart';

import 'package:mi_cine_flutter/core/errors/app_failure.dart';
import 'package:mi_cine_flutter/features/auth/domain/auth_repository.dart';
import 'package:mi_cine_flutter/features/auth/domain/auth_user.dart';
import 'package:mi_cine_flutter/features/auth/presentation/auth_view_model.dart';

class FakeAuthRepository implements AuthRepository {
  AuthUser? _user;
  bool shouldFail = false;

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get authStateChanges =>
      const Stream.empty();

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (shouldFail) {
      throw const AuthFailure(
        'Correo electrónico o contraseña incorrectos.',
      );
    }

    _user = AuthUser(
      id: 'test-user',
      email: email,
      name: 'Usuario Prueba',
    );

    return _user!;
  }

  @override
  Future<AuthUser?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return null;
  }

  @override
  Future<void> signOut() async {
    _user = null;
  }
}

void main() {
  late FakeAuthRepository repository;
  late AuthViewModel viewModel;

  setUp(() {
    repository = FakeAuthRepository();
    viewModel = AuthViewModel(repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  test('Estado inicial sin autenticación', () {
    expect(viewModel.isAuthenticated, isFalse);
    expect(viewModel.user, isNull);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
  });

  test('Inicio de sesión correcto', () async {
    final result = await viewModel.signIn(
      email: 'prueba@example.com',
      password: 'Prueba123!',
    );

    expect(result, isTrue);
    expect(viewModel.isAuthenticated, isTrue);
    expect(viewModel.user?.email, 'prueba@example.com');
    expect(viewModel.isLoading, isFalse);
  });

  test('Inicio de sesión incorrecto', () async {
    repository.shouldFail = true;

    final result = await viewModel.signIn(
      email: 'prueba@example.com',
      password: 'incorrecta',
    );

    expect(result, isFalse);
    expect(viewModel.isAuthenticated, isFalse);
    expect(
      viewModel.errorMessage,
      'Correo electrónico o contraseña incorrectos.',
    );
    expect(viewModel.isLoading, isFalse);
  });

  test('Registro requiere confirmar correo', () async {
    final result = await viewModel.signUp(
      name: 'Usuario Prueba',
      email: 'prueba@example.com',
      password: 'Prueba123!',
    );

    expect(result, isTrue);
    expect(viewModel.requiresEmailConfirmation, isTrue);
    expect(viewModel.isAuthenticated, isFalse);
  });

  test('Cierre de sesión correcto', () async {
    await viewModel.signIn(
      email: 'prueba@example.com',
      password: 'Prueba123!',
    );

    final result = await viewModel.signOut();

    expect(result, isTrue);
    expect(viewModel.isAuthenticated, isFalse);
    expect(viewModel.user, isNull);
  });
}
