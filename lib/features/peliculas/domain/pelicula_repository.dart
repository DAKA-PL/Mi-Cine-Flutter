import 'pelicula.dart';

abstract class PeliculaRepository {
  Future<List<Pelicula>> obtenerPeliculas();

  Future<Pelicula> obtenerPeliculaPorId(String id);

  Future<List<Pelicula>> buscarPeliculas(String titulo);

  Future<void> agregarPelicula(Pelicula pelicula);

  Future<void> editarPelicula(Pelicula pelicula);

  Future<void> eliminarPelicula(String id);

  Future<bool> tieneRegistrosRelacionados(String id);
}
