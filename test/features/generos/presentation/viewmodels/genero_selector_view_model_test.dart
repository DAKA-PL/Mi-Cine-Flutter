import 'package:flutter_test/flutter_test.dart';
import 'package:mi_cine_flutter/features/generos/domain/entities/genero.dart';
import 'package:mi_cine_flutter/features/generos/presentation/viewmodels/genero_selector_view_model.dart';

import '../../fakes/fake_genero_repository.dart';

void main() {
  late FakeGeneroRepository repository;
  late GeneroSelectorViewModel viewModel;

  final generosIniciales = [
    Genero(
      id: 'genero-001',
      nombre: 'Acción',
      usuarioId: 'usuario-001',
      createdAt: DateTime.utc(2026, 12, 4),
    ),
    Genero(
      id: 'genero-002',
      nombre: 'Comedia',
      usuarioId: 'usuario-002',
      createdAt: DateTime.utc(2026, 12, 4),
    ),
  ];

  setUp(() {
    repository = FakeGeneroRepository(generosIniciales: generosIniciales);

    viewModel = GeneroSelectorViewModel(repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  group('GeneroSelectorViewModel', () {
    test('Carga correctamente el catálogo de géneros', () async {
      await viewModel.cargarCatalogo();

      expect(viewModel.generos.length, 2);
      expect(viewModel.generos.first.nombre, 'Acción');
      expect(viewModel.generos.last.nombre, 'Comedia');
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isEmpty, isFalse);
    });

    test('Gestiona el estado de carga', () async {
      final carga = viewModel.cargarCatalogo();

      expect(viewModel.isLoading, isTrue);

      await carga;

      expect(viewModel.isLoading, isFalse);
    });

    test('Gestiona un catálogo vacío', () async {
      final selectorVacio = GeneroSelectorViewModel(FakeGeneroRepository());

      addTearDown(selectorVacio.dispose);

      await selectorVacio.cargarCatalogo();

      expect(selectorVacio.generos, isEmpty);
      expect(selectorVacio.isEmpty, isTrue);
      expect(selectorVacio.errorMessage, isNull);
    });

    test('Gestiona los errores de conexión', () async {
      repository.simularError = true;

      await viewModel.cargarCatalogo();

      expect(viewModel.errorMessage, 'Error simulado de conexión.');
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.isEmpty, isFalse);
    });

    test('Recupera el catálogo después de un error', () async {
      repository.simularError = true;

      await viewModel.cargarCatalogo();

      expect(viewModel.errorMessage, isNotNull);

      repository.simularError = false;

      await viewModel.cargarCatalogo();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.generos.length, 2);
      expect(viewModel.isLoading, isFalse);
    });

    test('La lista de géneros no permite modificaciones externas', () async {
      await viewModel.cargarCatalogo();

      expect(() => viewModel.generos.clear(), throwsUnsupportedError);

      expect(viewModel.generos.length, 2);
    });
  });
}
