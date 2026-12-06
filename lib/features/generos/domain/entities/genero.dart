class Genero {
  final String id;
  final String nombre;
  final String? descripcion;
  final String usuarioId;
  final DateTime createdAt;

  const Genero({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.usuarioId,
    required this.createdAt,
  });
}
