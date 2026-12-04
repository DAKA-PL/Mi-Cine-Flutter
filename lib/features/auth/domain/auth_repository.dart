import 'auth_user.dart';

abstract class AuthRepository {
  AuthUser? get currentUser;

  Stream<AuthUser?> get authStateChanges;

  Future<AuthUser> signIn({
    required String email,
    required String password,
  });

  Future<AuthUser?> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();
}