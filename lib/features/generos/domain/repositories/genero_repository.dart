import '../entities/genero.dart';

abstract class GeneroRepository {
  Future<List<Genero>> obtenerGeneros();

  Future<List<Genero>> obtenerCatalogoGeneros();

  Future<Genero> crearGenero({required String nombre, String? descripcion});

  Future<Genero> actualizarGenero({
    required String id,
    required String nombre,
    String? descripcion,
  });

  Future<void> eliminarGenero(String id);
}
