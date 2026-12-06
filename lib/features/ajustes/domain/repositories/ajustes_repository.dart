abstract class AjustesRepository {
  Future<bool> obtenerModoOscuro();

  Future<void> guardarModoOscuro(bool activado);
}
