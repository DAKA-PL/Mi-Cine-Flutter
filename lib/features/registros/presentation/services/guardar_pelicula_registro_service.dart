
import '../../data/datasources/registro_pelicula_datasource.dart';
import '../../domain/entities/registro.dart';
import '../../domain/repositories/registro_repository.dart';

class GuardarPeliculaRegistroService {
  
final RegistroPeliculaDatasource _peliculas;
final RegistroRepository _registros;

GuardarPeliculaRegistroService({
  required this._peliculas,
  required this._registros,
});


  Future<bool> guardar({
    required String titulo,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    final tituloLimpio = titulo.trim();

    // Validar antes de escribir en la base de datos.
    if (tituloLimpio.isEmpty) {
      throw ArgumentError(
        'Debes escribir el título de la película.',
      );
    }

    if (generoId.trim().isEmpty) {
      throw ArgumentError(
        'Debes seleccionar un género.',
      );
    }

    if (estado == EstadoRegistro.vista &&
        (calificacion == null ||
            calificacion < 1 ||
            calificacion > 5)) {
      throw ArgumentError(
        'Debes calificar la película de 1 a 5 estrellas.',
      );
    }

    if (estado == EstadoRegistro.pendiente &&
        calificacion != null) {
      throw ArgumentError(
        'Una película pendiente no debe tener calificación.',
      );
    }

    // Paso 1: crear o encontrar la película.
    final peliculaId =
        await _peliculas.crearPelicula(tituloLimpio);

    // Paso 2: guardar su registro.
    await _registros.crearRegistro(
      peliculaId: peliculaId,
      generoId: generoId,
      estado: estado,
      calificacion: calificacion,
    );

    // Solo llegamos aquí si ambas operaciones terminaron.
    return true;
  }
}
