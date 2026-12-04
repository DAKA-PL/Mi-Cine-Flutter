
import '../../domain/entities/registro.dart';

class RegistroModel extends Registro {
  const RegistroModel({
    required super.id,
    required super.usuarioId,
    required super.peliculaId,
    required super.generoId,
    required super.estado,
    super.calificacion,
    required super.createdAt,
  });

  // Convierte los datos JSON de Supabase a un objeto Dart.
  factory RegistroModel.fromJson(Map<String, dynamic> json) {
    return RegistroModel(
      id: json['id'] as String,
      usuarioId: json['usuario_id'] as String,
      peliculaId: json['pelicula_id'] as String,
      generoId: json['genero_id'] as String,
      estado: EstadoRegistro.values.byName(
        json['estado'] as String,
      ),
      calificacion: (json['calificacion'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  // Convierte la entidad a un mapa para Supabase.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'pelicula_id': peliculaId,
      'genero_id': generoId,
      'estado': estado.name,
      'calificacion': calificacion,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }

  // Crea un modelo a partir de una entidad de dominio.
  factory RegistroModel.fromEntity(Registro registro) {
    return RegistroModel(
      id: registro.id,
      usuarioId: registro.usuarioId,
      peliculaId: registro.peliculaId,
      generoId: registro.generoId,
      estado: registro.estado,
      calificacion: registro.calificacion,
      createdAt: registro.createdAt,
    );
  }
}
