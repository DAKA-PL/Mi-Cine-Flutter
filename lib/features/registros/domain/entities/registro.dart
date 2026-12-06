
enum EstadoRegistro {
  vista,
  pendiente,
}

class Registro {
  final String id;
  final String usuarioId;
  final String peliculaId;
  final String generoId;
  final EstadoRegistro estado;
  final int? calificacion;
  final DateTime createdAt;

  const Registro({
    required this.id,
    required this.usuarioId,
    required this.peliculaId,
    required this.generoId,
    required this.estado,
    this.calificacion,
    required this.createdAt,
  });

  bool get estaVista => estado == EstadoRegistro.vista;

  bool get estaPendiente =>
      estado == EstadoRegistro.pendiente;
}
