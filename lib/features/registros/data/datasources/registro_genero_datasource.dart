
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../presentation/widgets/registro_opcion.dart';

class RegistroGeneroDatasource {
  final SupabaseClient _supabase;

  RegistroGeneroDatasource(this._supabase);

  String get _usuarioId {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw StateError(
        'Debes iniciar sesión para gestionar géneros.',
      );
    }

    return usuario.id;
  }

  // Consultar los géneros del usuario.
  Future<List<RegistroOpcion>> obtenerGeneros() async {
    final usuarioId = _usuarioId;

    final respuesta = await _supabase
        .from('generos')
        .select('id, nombre')
        .eq('usuario_id', usuarioId)
        .order('nombre', ascending: true);

    return respuesta.map((genero) {
      return RegistroOpcion(
        id: genero['id'] as String,
        nombre: genero['nombre'] as String,
      );
    }).toList();
  }

  // Agregar un género nuevo.
  Future<RegistroOpcion> agregarGenero(
    String nombre,
  ) async {
    final nombreLimpio = nombre.trim();

    if (nombreLimpio.isEmpty) {
      throw ArgumentError(
        'Debes escribir el nombre del género.',
      );
    }

    // Revisar si el género ya existe.
    final generos = await obtenerGeneros();

    final existe = generos.any(
      (genero) =>
          genero.nombre.trim().toLowerCase() ==
          nombreLimpio.toLowerCase(),
    );

    if (existe) {
      throw StateError(
        'El género ya existe.',
      );
    }

    // Guardar el género en Supabase.
    final respuesta = await _supabase
        .from('generos')
        .insert({
          'nombre': nombreLimpio,
          'usuario_id': _usuarioId,
        })
        .select('id, nombre')
        .single();

    return RegistroOpcion(
      id: respuesta['id'] as String,
      nombre: respuesta['nombre'] as String,
    );
  }
}
