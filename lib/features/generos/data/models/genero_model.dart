import '../../domain/entities/genero.dart';

class GeneroModel extends Genero {
  const GeneroModel({
    required super.id,
    required super.nombre,
    super.descripcion,
    required super.usuarioId,
    required super.createdAt,
  });

  factory GeneroModel.fromJson(Map<String, dynamic> json) {
    return GeneroModel(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      usuarioId: json['usuario_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'usuario_id': usuarioId,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }
}
