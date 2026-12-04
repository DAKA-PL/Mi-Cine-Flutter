class GeneroException implements Exception {
  final String message;

  const GeneroException(this.message);

  @override
  String toString() => message;
}

class GeneroDuplicadoException extends GeneroException {
  const GeneroDuplicadoException()
    : super('Ya existe un género con ese nombre.');
}

class GeneroNombreInvalidoException extends GeneroException {
  const GeneroNombreInvalidoException()
    : super('El nombre del género es obligatorio.');
}
