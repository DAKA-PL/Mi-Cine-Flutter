
import 'registro.dart';

class HistorialPelicula {
  final String registroId;
  final String peliculaId;
  final String generoId;
  final String titulo;
  final String generoNombre;
  final EstadoRegistro estado;
  final int? calificacion;
  final DateTime fechaRegistro;

  const HistorialPelicula({
    required this.registroId,
    required this.peliculaId,
    required this.generoId,
    required this.titulo,
    required this.generoNombre,
    required this.estado,
    this.calificacion,
    required this.fechaRegistro,
  });

  bool get estaVista => estado == EstadoRegistro.vista;
}
