import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/genero_model.dart';

class GeneroService {
  final SupabaseClient _client;

  GeneroService(this._client);

  static const String _tabla = 'generos';

  String _obtenerUsuarioId() {
    final usuario = _client.auth.currentUser;

    if (usuario == null) {
      throw StateError('No hay un usuario autenticado.');
    }

    return usuario.id;
  }

  // Consultar los géneros del usuario.
  Future<List<GeneroModel>> obtenerGeneros() async {
    final usuarioId = _obtenerUsuarioId();

    final respuesta = await _client
        .from(_tabla)
        .select()
        .eq('usuario_id', usuarioId)
        .order('nombre', ascending: true);

    return respuesta.map((json) => GeneroModel.fromJson(json)).toList();
  }

  // Registrar un nuevo género.
  Future<GeneroModel> crearGenero({
    required String nombre,
    String? descripcion,
  }) async {
    final usuarioId = _obtenerUsuarioId();

    final respuesta = await _client
        .from(_tabla)
        .insert({
          'nombre': nombre.trim(),
          'descripcion': descripcion?.trim(),
          'usuario_id': usuarioId,
        })
        .select()
        .single();

    return GeneroModel.fromJson(respuesta);
  }

  // Consultar el catálogo de géneros disponibles.
  Future<List<GeneroModel>> obtenerCatalogoGeneros() async {
    _obtenerUsuarioId();

    final respuesta = await _client
        .from(_tabla)
        .select()
        .order('nombre', ascending: true);

    return respuesta.map((json) => GeneroModel.fromJson(json)).toList();
  }

  // Actualizar un género existente.
  Future<GeneroModel> actualizarGenero({
    required String id,
    required String nombre,
    String? descripcion,
  }) async {
    final usuarioId = _obtenerUsuarioId();

    final respuesta = await _client
        .from(_tabla)
        .update({'nombre': nombre.trim(), 'descripcion': descripcion?.trim()})
        .eq('id', id)
        .eq('usuario_id', usuarioId)
        .select()
        .single();

    return GeneroModel.fromJson(respuesta);
  }

  // Eliminar un género.
  Future<void> eliminarGenero(String id) async {
    final usuarioId = _obtenerUsuarioId();

    await _client
        .from(_tabla)
        .delete()
        .eq('id', id)
        .eq('usuario_id', usuarioId);
  }
}
