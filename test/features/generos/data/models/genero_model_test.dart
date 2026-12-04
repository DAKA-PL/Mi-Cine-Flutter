import 'package:flutter_test/flutter_test.dart';
import 'package:mi_cine_flutter/features/generos/data/models/genero_model.dart';

void main() {
  group('GeneroModel', () {
    final json = <String, dynamic>{
      'id': 'genero-001',
      'nombre': 'Acción',
      'descripcion': 'Películas de acción y aventuras.',
      'usuario_id': 'usuario-001',
      'created_at': '2026-12-04T12:00:00.000Z',
    };

    test('Convierte correctamente JSON a GeneroModel', () {
      final genero = GeneroModel.fromJson(json);

      expect(genero.id, 'genero-001');
      expect(genero.nombre, 'Acción');
      expect(genero.descripcion, 'Películas de acción y aventuras.');
      expect(genero.usuarioId, 'usuario-001');
      expect(genero.createdAt, DateTime.utc(2026, 12, 4, 12));
    });

    test('Convierte correctamente GeneroModel a JSON', () {
      final genero = GeneroModel.fromJson(json);

      final resultado = genero.toJson();

      expect(resultado, json);
    });

    test('Permite una descripción nula', () {
      final jsonSinDescripcion = {...json, 'descripcion': null};

      final genero = GeneroModel.fromJson(jsonSinDescripcion);

      expect(genero.descripcion, isNull);
      expect(genero.toJson()['descripcion'], isNull);
    });
  });
}
