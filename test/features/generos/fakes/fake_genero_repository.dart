import 'package:mi_cine_flutter/features/generos/domain/entities/genero.dart';
import 'package:mi_cine_flutter/features/generos/domain/exceptions/genero_exception.dart';
import 'package:mi_cine_flutter/features/generos/domain/repositories/genero_repository.dart';

class FakeGeneroRepository implements GeneroRepository {
  final List<Genero> _generos;
  int _contador = 0;

  bool simularError = false;

  FakeGeneroRepository({List<Genero> generosIniciales = const []})
    : _generos = List.of(generosIniciales);

  void _verificarError() {
    if (simularError) {
      throw const GeneroException('Error simulado de conexión.');
    }
  }

  void _validarNombre(String nombre, {String? excluirId}) {
    final normalizado = nombre.trim().toLowerCase();

    if (normalizado.isEmpty) {
      throw const GeneroNombreInvalidoException();
    }

    final existe = _generos.any(
      (genero) =>
          genero.id != excluirId &&
          genero.nombre.trim().toLowerCase() == normalizado,
    );

    if (existe) {
      throw const GeneroDuplicadoException();
    }
  }

  @override
  Future<List<Genero>> obtenerGeneros() async {
    _verificarError();

    return List.of(_generos);
  }

  @override
  Future<List<Genero>> obtenerCatalogoGeneros() async {
    _verificarError();

    return List.of(_generos);
  }

  @override
  Future<Genero> crearGenero({
    required String nombre,
    String? descripcion,
  }) async {
    _verificarError();
    _validarNombre(nombre);

    String id;

    do {
      id = 'fake-genero-${++_contador}';
    } while (_generos.any((genero) => genero.id == id));

    final genero = Genero(
      id: id,
      nombre: nombre.trim(),
      descripcion: descripcion,
      usuarioId: 'usuario-prueba',
      createdAt: DateTime.utc(2026, 12, 4),
    );

    _generos.add(genero);

    return genero;
  }

  @override
  Future<Genero> actualizarGenero({
    required String id,
    required String nombre,
    String? descripcion,
  }) async {
    _verificarError();
    _validarNombre(nombre, excluirId: id);

    final index = _generos.indexWhere((genero) => genero.id == id);

    if (index == -1) {
      throw const GeneroException('Género no encontrado.');
    }

    final anterior = _generos[index];

    final actualizado = Genero(
      id: anterior.id,
      nombre: nombre.trim(),
      descripcion: descripcion,
      usuarioId: anterior.usuarioId,
      createdAt: anterior.createdAt,
    );

    _generos[index] = actualizado;

    return actualizado;
  }

  @override
  Future<void> eliminarGenero(String id) async {
    _verificarError();

    final index = _generos.indexWhere((genero) => genero.id == id);

    if (index == -1) {
      throw const GeneroException('Género no encontrado.');
    }

    _generos.removeAt(index);
  }
}
