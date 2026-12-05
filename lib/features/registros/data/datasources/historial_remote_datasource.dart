
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/historial_pelicula.dart';
import '../../domain/entities/registro.dart';

class HistorialRemoteDatasource {
  final SupabaseClient _supabase;

  HistorialRemoteDatasource(this._supabase);

  Future<List<HistorialPelicula>> obtenerHistorial() async {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw StateError(
        'Debes iniciar sesión para consultar el historial.',
      );
    }

    // 1. Obtener los registros del usuario.
    final registros = await _supabase
        .from('registros_peliculas')
        .select(
          'id, pelicula_id, genero_id, estado, '
          'calificacion, fecha_registro',
        )
        .eq('usuario_id', usuario.id)
        .order('fecha_registro', ascending: false);

    if (registros.isEmpty) {
      return [];
    }

    // 2. Reunir identificadores sin duplicados.
    final peliculaIds = registros
        .map((registro) => registro['pelicula_id'] as String)
        .toSet()
        .toList();

    final generoIds = registros
        .map((registro) => registro['genero_id'] as String)
        .toSet()
        .toList();

    // 3. Consultar los títulos de las películas.
    final peliculas = await _supabase
        .from('peliculas')
        .select('id, titulo')
        .eq('usuario_id', usuario.id)
        .inFilter('id', peliculaIds);

    // 4. Consultar los nombres de los géneros.
    final generos = await _supabase
        .from('generos')
        .select('id, nombre')
        .eq('usuario_id', usuario.id)
        .inFilter('id', generoIds);

    // 5. Organizar los resultados por UUID.
    final titulosPorId = <String, String>{
      for (final pelicula in peliculas)
        pelicula['id'] as String:
            pelicula['titulo'] as String,
    };

    final generosPorId = <String, String>{
      for (final genero in generos)
        genero['id'] as String:
            genero['nombre'] as String,
    };

    // 6. Preparar el historial para mostrarlo.
    return registros.map((registro) {
      final peliculaId =
          registro['pelicula_id'] as String;

      final generoId =
          registro['genero_id'] as String;

      final estadoTexto =
          registro['estado'] as String;

      return HistorialPelicula(
        registroId: registro['id'] as String,
        peliculaId: peliculaId,
        generoId: generoId,
        titulo: titulosPorId[peliculaId] ??
            'Película no disponible',
        generoNombre: generosPorId[generoId] ??
            'Género no disponible',
        estado: EstadoRegistro.values.byName(
          estadoTexto,
        ),
        calificacion:
            (registro['calificacion'] as num?)?.toInt(),
        fechaRegistro: DateTime.parse(
          registro['fecha_registro'] as String,
        ).toLocal(),
      );
    }).toList();
  }
}
