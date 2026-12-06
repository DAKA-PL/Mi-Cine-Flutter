class Pelicula {
  final String id;
  final String titulo;
  final String sinopsis;
  final String director;
  final int? anio;
  final String? posterUrl;
  final String userId;

  const Pelicula({
    required this.id,
    required this.titulo,
    required this.sinopsis,
    required this.director,
    required this.anio,
    this.posterUrl,
    required this.userId,
  });

  factory Pelicula.fromJson(Map<String, dynamic> json) {
    return Pelicula(
      id: json['id'].toString(),
      titulo: json['titulo'] as String,
      sinopsis: json['descripcion'] as String? ?? '',
      director: json['director'] as String? ?? '',
      anio: json['anio'] as int?,
      posterUrl: json['imagen_url'] as String?,
      userId: json['usuario_id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'titulo': titulo,
      'descripcion': sinopsis,
      'director': director,
      'anio': anio,
      'imagen_url': posterUrl,
      'usuario_id': userId,
    };
  }
}
