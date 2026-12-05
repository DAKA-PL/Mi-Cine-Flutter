
import '../../domain/entities/registro.dart';
import '../../domain/repositories/registro_repository.dart';
import '../datasources/registro_remote_datasource.dart';

class RegistroRepositoryImpl implements RegistroRepository {
  final RegistroRemoteDataSource _dataSource;

  RegistroRepositoryImpl(this._dataSource);

  @override
  Future<List<Registro>> obtenerRegistros() async {
    return await _dataSource.obtenerRegistros();
  }

  @override
  Future<void> crearRegistro({
    required String peliculaId,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    await _dataSource.crearRegistro(
      peliculaId: peliculaId,
      generoId: generoId,
      estado: estado,
      calificacion: calificacion,
    );
  }

  @override
  Future<void> actualizarRegistro({
    required String id,
    required String peliculaId,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    await _dataSource.actualizarRegistro(
      id: id,
      peliculaId: peliculaId,
      generoId: generoId,
      estado: estado,
      calificacion: calificacion,
    );
  }

  @override
  Future<void> eliminarRegistro(String id) async {
    await _dataSource.eliminarRegistro(id);
  }
}
