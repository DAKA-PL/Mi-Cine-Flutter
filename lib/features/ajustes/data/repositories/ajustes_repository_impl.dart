import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/ajustes_repository.dart';

class AjustesRepositoryImpl implements AjustesRepository {
  final SharedPreferencesAsync _preferences;

  AjustesRepositoryImpl(this._preferences);

  static const String _modoOscuroKey = 'modo_oscuro';

  @override
  Future<bool> obtenerModoOscuro() async {
    return await _preferences.getBool(_modoOscuroKey) ?? false;
  }

  @override
  Future<void> guardarModoOscuro(bool activado) async {
    await _preferences.setBool(_modoOscuroKey, activado);
  }
}
