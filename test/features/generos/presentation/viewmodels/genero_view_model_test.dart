import 'package:flutter_test/flutter_test.dart';
import 'package:mi_cine_flutter/features/generos/domain/entities/genero.dart';
import 'package:mi_cine_flutter/features/generos/presentation/viewmodels/genero_view_model.dart';

import '../../fakes/fake_genero_repository.dart';

void main() {
  late FakeGeneroRepository repository;
  late GeneroViewModel viewModel;

  final generoInicial = Genero(
    id: 'genero-001',
    nombre: 'Acción',
    descripcion: 'Películas de acción.',
    usuarioId: 'usuario-prueba',
    createdAt: DateTime.utc(2026, 12, 4),
  );

  setUp(() {
    repository = FakeGeneroRepository(generosIniciales: [generoInicial]);

    viewModel = GeneroViewModel(repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  group('GeneroViewModel', () {
    test('Carga correctamente los géneros', () async {
      await viewModel.cargarGeneros();

      expect(viewModel.generos.length, 1);
      expect(viewModel.generos.first.nombre, 'Acción');
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isEmpty, isFalse);
    });

    test('Gestiona el estado de carga', () async {
      final carga = viewModel.cargarGeneros();

      expect(viewModel.isLoading, isTrue);

      await carga;

      expect(viewModel.isLoading, isFalse);
    });

    test('Gestiona el estado vacío', () async {
      final viewModelVacio = GeneroViewModel(FakeGeneroRepository());

      addTearDown(viewModelVacio.dispose);

      await viewModelVacio.cargarGeneros();

      expect(viewModelVacio.generos, isEmpty);
      expect(viewModelVacio.isEmpty, isTrue);
      expect(viewModelVacio.errorMessage, isNull);
    });

    test('Gestiona los errores de conexión', () async {
      repository.simularError = true;

      await viewModel.cargarGeneros();

      expect(viewModel.errorMessage, 'Error simulado de conexión.');
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.isEmpty, isFalse);
    });

    test('Recupera el listado después de un error', () async {
      repository.simularError = true;

      await viewModel.cargarGeneros();

      expect(viewModel.errorMessage, isNotNull);

      repository.simularError = false;

      await viewModel.cargarGeneros();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.generos.length, 1);
    });

    test('Crea un género correctamente', () async {
      await viewModel.cargarGeneros();

      final resultado = await viewModel.crearGenero(
        nombre: 'Comedia',
        descripcion: 'Películas de humor.',
      );

      expect(resultado, isTrue);
      expect(viewModel.generos.length, 2);
      expect(
        viewModel.generos.any((genero) => genero.nombre == 'Comedia'),
        isTrue,
      );
      expect(viewModel.isSaving, isFalse);
    });

    test('Edita un género correctamente', () async {
      await viewModel.cargarGeneros();

      final resultado = await viewModel.actualizarGenero(
        id: generoInicial.id,
        nombre: 'Aventura',
        descripcion: 'Películas de aventuras.',
      );

      expect(resultado, isTrue);
      expect(viewModel.generos.length, 1);
      expect(viewModel.generos.first.nombre, 'Aventura');
      expect(viewModel.generos.first.id, generoInicial.id);
    });

    test('Elimina un género correctamente', () async {
      await viewModel.cargarGeneros();

      final resultado = await viewModel.eliminarGenero(generoInicial.id);

      expect(resultado, isTrue);
      expect(viewModel.generos, isEmpty);
      expect(viewModel.isEmpty, isTrue);
    });

    test('Rechaza nombres duplicados', () async {
      await viewModel.cargarGeneros();

      final resultado = await viewModel.crearGenero(nombre: '  ACCIÓN  ');

      expect(resultado, isFalse);
      expect(viewModel.generos.length, 1);
      expect(viewModel.errorMessage, 'Ya existe un género con ese nombre.');
      expect(viewModel.isSaving, isFalse);
    });

    test('Rechaza nombres vacíos', () async {
      await viewModel.cargarGeneros();

      final resultado = await viewModel.crearGenero(nombre: '   ');

      expect(resultado, isFalse);
      expect(viewModel.errorMessage, 'El nombre del género es obligatorio.');
      expect(viewModel.generos.length, 1);
    });

    test('Conserva los datos si falla una eliminación', () async {
      await viewModel.cargarGeneros();

      repository.simularError = true;

      final resultado = await viewModel.eliminarGenero(generoInicial.id);

      expect(resultado, isFalse);
      expect(viewModel.generos.length, 1);
      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.isSaving, isFalse);
    });
  });
}
