import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/genero.dart';
import '../../domain/exceptions/genero_exception.dart';
import '../../domain/repositories/genero_repository.dart';
import '../services/genero_service.dart';

class GeneroRepositoryImpl implements GeneroRepository {
  final GeneroService _service;

  GeneroRepositoryImpl(this._service);

  Future<T> _ejecutar<T>(Future<T> Function() operacion) async {
    try {
      return await operacion();
    } on GeneroException {
      rethrow;
    } on TimeoutException {
      throw const GeneroException(
        'La conexión tardó demasiado. Inténtalo nuevamente.',
      );
    } on AuthException {
      throw const GeneroException('No se pudo verificar tu sesión.');
    } on PostgrestException catch (error) {
      if (error.code == '23505') {
        throw const GeneroDuplicadoException();
      }

      if (error.code == '23503') {
        throw const GeneroException(
          'No se puede completar la operación porque existen datos relacionados.',
        );
      }

      if (error.code == '42501') {
        throw const GeneroException(
          'No tienes permisos para realizar esta operación.',
        );
      }

      throw const GeneroException(
        'No se pudo completar la operación en la base de datos.',
      );
    } on StateError {
      throw const GeneroException(
        'No se pudo completar la operación. Verifica tu sesión.',
      );
    } catch (_) {
      throw const GeneroException(
        'Ocurrió un error inesperado. Inténtalo nuevamente.',
      );
    }
  }

  Future<void> _validarNombre(String nombre, {String? excluirId}) async {
    final nombreNormalizado = nombre.trim().toLowerCase();

    if (nombreNormalizado.isEmpty) {
      throw const GeneroNombreInvalidoException();
    }

    final generos = await _service.obtenerGeneros();

    final existe = generos.any(
      (genero) =>
          genero.id != excluirId &&
          genero.nombre.trim().toLowerCase() == nombreNormalizado,
    );

    if (existe) {
      throw const GeneroDuplicadoException();
    }
  }

  @override
  Future<List<Genero>> obtenerGeneros() {
    return _ejecutar(() => _service.obtenerGeneros());
  }

  @override
  Future<List<Genero>> obtenerCatalogoGeneros() {
    return _ejecutar(() => _service.obtenerCatalogoGeneros());
  }

  @override
  Future<Genero> crearGenero({required String nombre, String? descripcion}) {
    return _ejecutar(() async {
      await _validarNombre(nombre);

      return await _service.crearGenero(
        nombre: nombre.trim(),
        descripcion: descripcion,
      );
    });
  }

  @override
  Future<Genero> actualizarGenero({
    required String id,
    required String nombre,
    String? descripcion,
  }) {
    return _ejecutar(() async {
      await _validarNombre(nombre, excluirId: id);

      return await _service.actualizarGenero(
        id: id,
        nombre: nombre.trim(),
        descripcion: descripcion,
      );
    });
  }

  @override
  Future<void> eliminarGenero(String id) {
    return _ejecutar(() => _service.eliminarGenero(id));
  }
}
