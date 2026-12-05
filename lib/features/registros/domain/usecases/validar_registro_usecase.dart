
import '../entities/registro.dart';

class ValidarRegistroUseCase {
  String? validar({
    required String peliculaId,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) {
    if (peliculaId.trim().isEmpty) {
      return 'Debes seleccionar una película.';
    }

    if (generoId.trim().isEmpty) {
      return 'Debes seleccionar un género.';
    }

    if (estado == EstadoRegistro.vista) {
      if (calificacion == null) {
        return 'Debes calificar la película vista.';
      }

      if (calificacion < 1 || calificacion > 5) {
        return 'La calificación debe estar entre 1 y 5.';
      }
    }

    if (estado == EstadoRegistro.pendiente &&
        calificacion != null) {
      return 'Una película pendiente no debe tener calificación.';
    }

    return null;
  }
}
