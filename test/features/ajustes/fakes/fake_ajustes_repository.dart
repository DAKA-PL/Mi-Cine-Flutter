import 'package:mi_cine_flutter/features/ajustes/domain/repositories/ajustes_repository.dart';

class FakeAjustesRepository implements AjustesRepository {
  bool modoOscuroGuardado;
  bool simularErrorLectura = false;
  bool simularErrorGuardado = false;

  FakeAjustesRepository({this.modoOscuroGuardado = false});

  @override
  Future<bool> obtenerModoOscuro() async {
    if (simularErrorLectura) {
      throw Exception('Error simulado de lectura.');
    }

    return modoOscuroGuardado;
  }

  @override
  Future<void> guardarModoOscuro(bool activado) async {
    if (simularErrorGuardado) {
      throw Exception('Error simulado de guardado.');
    }

    modoOscuroGuardado = activado;
  }
}
