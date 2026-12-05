
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/registro.dart';
import '../models/registro_model.dart';

class RegistroRemoteDataSource {
  final SupabaseClient _supabase;

  RegistroRemoteDataSource(this._supabase);

  // Obtiene el usuario que inició sesión.
  String get _usuarioId {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw StateError(
        'Debes iniciar sesión para gestionar tus registros.',
      );
    }

    return usuario.id;
  }

  // Consultar el historial del usuario.
  Future<List<RegistroModel>> obtenerRegistros() async {
    final usuarioId = _usuarioId;

    final respuesta = await _supabase
        .from('registros_peliculas')
        .select()
        .eq('usuario_id', usuarioId)
        .order('fecha_registro', ascending: false);

    return respuesta
        .map((json) => RegistroModel.fromJson(json))
        .toList();
  }

  // Guardar un registro en PostgreSQL.
  Future<void> crearRegistro({
    required String peliculaId,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    final usuarioId = _usuarioId;

    await _supabase.from('registros_peliculas').insert({
      'usuario_id': usuarioId,
      'pelicula_id': peliculaId,
      'genero_id': generoId,
      'estado': estado.name,
      'calificacion': calificacion,
    });
  }

  // Modificar un registro existente.
  Future<void> actualizarRegistro({
    required String id,
    required String peliculaId,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) async {
    final usuarioId = _usuarioId;

    await _supabase
        .from('registros_peliculas')
        .update({
          'pelicula_id': peliculaId,
          'genero_id': generoId,
          'estado': estado.name,
          'calificacion': calificacion,
        })
        .eq('id', id)
        .eq('usuario_id', usuarioId);
  }

  // Eliminar un registro del usuario.
  Future<void> eliminarRegistro(String id) async {
    final usuarioId = _usuarioId;

    await _supabase
        .from('registros_peliculas')
        .delete()
        .eq('id', id)
        .eq('usuario_id', usuarioId);
  }
}
