
import '../entities/registro.dart';

abstract class RegistroRepository {
  // Consultar los registros del usuario autenticado.
  Future<List<Registro>> obtenerRegistros();

  // Guardar un nuevo registro.
  Future<void> crearRegistro({
    required String peliculaId,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  });

  // Actualizar un registro existente.
  Future<void> actualizarRegistro({
    required String id,
    required String peliculaId,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  });

  // Eliminar un registro existente.
  Future<void> eliminarRegistro(String id);
}
