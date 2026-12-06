
import 'package:supabase_flutter/supabase_flutter.dart';

class RegistroPeliculaDatasource {
  final SupabaseClient _supabase;

  RegistroPeliculaDatasource(this._supabase);

  String get _usuarioId {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw StateError(
        'Debes iniciar sesión para agregar películas.',
      );
    }

    return usuario.id;
  }

  // Busca una película existente del usuario.
  Future<String?> buscarPeliculaPorTitulo(
    String titulo,
  ) async {
    final tituloLimpio = titulo.trim();

    if (tituloLimpio.isEmpty) {
      return null;
    }

    final respuesta = await _supabase
        .from('peliculas')
        .select('id, titulo')
        .eq('usuario_id', _usuarioId);

    for (final pelicula in respuesta) {
      final tituloExistente =
          (pelicula['titulo'] as String).trim();

      if (tituloExistente.toLowerCase() ==
          tituloLimpio.toLowerCase()) {
        return pelicula['id'] as String;
      }
    }

    return null;
  }

  // Crea la película y devuelve su UUID.
  Future<String> crearPelicula(
    String titulo,
  ) async {
    final tituloLimpio = titulo.trim();

    if (tituloLimpio.isEmpty) {
      throw ArgumentError(
        'Debes escribir el título de la película.',
      );
    }

    // Reutilizamos una película si ya existe.
    final peliculaExistente =
        await buscarPeliculaPorTitulo(tituloLimpio);

    if (peliculaExistente != null) {
      return peliculaExistente;
    }

    final respuesta = await _supabase
        .from('peliculas')
        .insert({
          'titulo': tituloLimpio,
          'usuario_id': _usuarioId,
        })
        .select('id')
        .single();

    return respuesta['id'] as String;
  }
}
