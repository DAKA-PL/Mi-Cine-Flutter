class AppFailure implements Exception {
  final String message;

  const AppFailure(this.message);

  @override
  String toString() => message;
}

class AuthFailure extends AppFailure {
  const AuthFailure(super.message);
}

class NetworkFailure extends AppFailure {
  const NetworkFailure([
    super.message = 'Comprueba tu conexión a internet.',
  ]);
}

class DatabaseFailure extends AppFailure {
  const DatabaseFailure(super.message);
}

class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure([
    super.message = 'Ocurrió un error inesperado.',
  ]);
}