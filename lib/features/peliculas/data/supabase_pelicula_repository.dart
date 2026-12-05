import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/pelicula.dart';
import '../domain/pelicula_repository.dart';

class SupabasePeliculaRepository implements PeliculaRepository {
  final SupabaseClient _client;

  SupabasePeliculaRepository(this._client);

  String get _userId {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception('Debes iniciar sesión.');
    }

    return user.id;
  }

  @override
  Future<List<Pelicula>> obtenerPeliculas() async {
    final data = await _client.from('peliculas').select().order('titulo');

    return data.map((json) => Pelicula.fromJson(json)).toList();
  }

  @override
  Future<Pelicula> obtenerPeliculaPorId(String id) async {
    final data = await _client.from('peliculas').select().eq('id', id).single();

    return Pelicula.fromJson(data);
  }

  @override
  Future<List<Pelicula>> buscarPeliculas(String titulo) async {
    final data = await _client
        .from('peliculas')
        .select()
        .ilike('titulo', '%${titulo.trim()}%')
        .order('titulo');

    return data.map((json) => Pelicula.fromJson(json)).toList();
  }

  @override
  Future<void> agregarPelicula(Pelicula pelicula) async {
    final datos = pelicula.toJson();
    datos['usuario_id'] = _userId;

    await _client.from('peliculas').insert(datos);
  }

  @override
  Future<void> editarPelicula(Pelicula pelicula) async {
    final datos = pelicula.toJson();
    datos.remove('usuario_id');

    final resultado = await _client
        .from('peliculas')
        .update(datos)
        .eq('id', pelicula.id)
        .eq('usuario_id', _userId)
        .select('id');

    if (resultado.isEmpty) {
      throw Exception('No puedes editar esta película.');
    }
  }

  @override
  Future<bool> tieneRegistrosRelacionados(String id) async {
    final data = await _client
        .from('registros_peliculas')
        .select('id')
        .eq('pelicula_id', id)
        .limit(1);

    return data.isNotEmpty;
  }

  @override
  Future<void> eliminarPelicula(String id) async {
    final usuario = _userId;

    if (await tieneRegistrosRelacionados(id)) {
      throw Exception(
        'No puedes eliminar una película que tiene registros relacionados.',
      );
    }

    try {
      final resultado = await _client
          .from('peliculas')
          .delete()
          .eq('id', id)
          .eq('usuario_id', usuario)
          .select('id');

      if (resultado.isEmpty) {
        throw Exception('No puedes eliminar esta película.');
      }
    } on PostgrestException catch (error) {
      if (error.code == '23503') {
        throw Exception('La película tiene registros relacionados.');
      }

      rethrow;
    }
  }
}
