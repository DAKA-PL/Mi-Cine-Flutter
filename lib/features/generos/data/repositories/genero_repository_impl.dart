import '../../domain/entities/genero.dart';
import '../../domain/repositories/genero_repository.dart';
import '../services/genero_service.dart';

class GeneroRepositoryImpl implements GeneroRepository {
  final GeneroService _service;

  GeneroRepositoryImpl(this._service);

  @override
  Future<List<Genero>> obtenerGeneros() async {
    return await _service.obtenerGeneros();
  }

  @override
  Future<List<Genero>> obtenerCatalogoGeneros() async {
    return await _service.obtenerCatalogoGeneros();
  }

  @override
  Future<Genero> crearGenero({
    required String nombre,
    String? descripcion,
  }) async {
    return await _service.crearGenero(nombre: nombre, descripcion: descripcion);
  }

  @override
  Future<Genero> actualizarGenero({
    required String id,
    required String nombre,
    String? descripcion,
  }) async {
    return await _service.actualizarGenero(
      id: id,
      nombre: nombre,
      descripcion: descripcion,
    );
  }

  @override
  Future<void> eliminarGenero(String id) async {
    await _service.eliminarGenero(id);
  }
}
