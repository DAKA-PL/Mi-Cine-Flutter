import '../../../../core/errors/app_failure.dart';

class GeneroException extends AppFailure {
  const GeneroException(super.message);
}

class GeneroDuplicadoException extends GeneroException {
  const GeneroDuplicadoException()
    : super('Ya existe un género con ese nombre.');
}

class GeneroNombreInvalidoException extends GeneroException {
  const GeneroNombreInvalidoException()
    : super('El nombre del género es obligatorio.');
}
