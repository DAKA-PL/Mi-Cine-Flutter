import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_cine_flutter/features/ajustes/presentation/viewmodels/ajustes_view_model.dart';

import '../../fakes/fake_ajustes_repository.dart';

void main() {
  late FakeAjustesRepository repository;
  late AjustesViewModel viewModel;

  setUp(() {
    repository = FakeAjustesRepository();
    viewModel = AjustesViewModel(repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  group('AjustesViewModel', () {
    test('Inicia con el modo claro predeterminado', () {
      expect(viewModel.modoOscuro, isFalse);
      expect(viewModel.themeMode, ThemeMode.light);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.isSaving, isFalse);
      expect(viewModel.errorMessage, isNull);
    });

    test('Recupera el modo oscuro guardado', () async {
      repository.modoOscuroGuardado = true;

      await viewModel.cargarPreferencias();

      expect(viewModel.modoOscuro, isTrue);
      expect(viewModel.themeMode, ThemeMode.dark);
    });

    test('Activa y guarda el modo oscuro', () async {
      final resultado = await viewModel.cambiarModoOscuro(true);

      expect(resultado, isTrue);
      expect(viewModel.modoOscuro, isTrue);
      expect(viewModel.themeMode, ThemeMode.dark);
      expect(repository.modoOscuroGuardado, isTrue);
    });

    test('Permite regresar al modo claro', () async {
      await viewModel.cambiarModoOscuro(true);

      final resultado = await viewModel.cambiarModoOscuro(false);

      expect(resultado, isTrue);
      expect(viewModel.modoOscuro, isFalse);
      expect(viewModel.themeMode, ThemeMode.light);
      expect(repository.modoOscuroGuardado, isFalse);
    });

    test('Recupera la preferencia en otro ViewModel', () async {
      await viewModel.cambiarModoOscuro(true);

      final nuevoViewModel = AjustesViewModel(repository);
      addTearDown(nuevoViewModel.dispose);

      await nuevoViewModel.cargarPreferencias();

      expect(nuevoViewModel.modoOscuro, isTrue);
      expect(nuevoViewModel.themeMode, ThemeMode.dark);
    });

    test('Gestiona el estado de carga', () async {
      final operacion = viewModel.cargarPreferencias();

      expect(viewModel.isLoading, isTrue);

      await operacion;

      expect(viewModel.isLoading, isFalse);
    });

    test('Gestiona el estado de guardado', () async {
      final operacion = viewModel.cambiarModoOscuro(true);

      expect(viewModel.isSaving, isTrue);

      await operacion;

      expect(viewModel.isSaving, isFalse);
    });

    test('Gestiona errores de lectura', () async {
      repository.simularErrorLectura = true;

      await viewModel.cargarPreferencias();

      expect(viewModel.errorMessage, 'No se pudieron cargar las preferencias.');

      expect(viewModel.isLoading, isFalse);
    });

    test('Gestiona errores de guardado', () async {
      repository.simularErrorGuardado = true;

      final resultado = await viewModel.cambiarModoOscuro(true);

      expect(resultado, isFalse);

      expect(viewModel.errorMessage, 'No se pudo guardar la preferencia.');

      expect(viewModel.isSaving, isFalse);
    });

    test('Conserva el tema anterior si falla el guardado', () async {
      await viewModel.cambiarModoOscuro(true);

      repository.simularErrorGuardado = true;

      final resultado = await viewModel.cambiarModoOscuro(false);

      expect(resultado, isFalse);
      expect(viewModel.modoOscuro, isTrue);
      expect(viewModel.themeMode, ThemeMode.dark);
      expect(repository.modoOscuroGuardado, isTrue);
    });

    test('Recupera las preferencias después de un error', () async {
      repository.simularErrorLectura = true;

      await viewModel.cargarPreferencias();

      expect(viewModel.errorMessage, isNotNull);

      repository.simularErrorLectura = false;
      repository.modoOscuroGuardado = true;

      await viewModel.cargarPreferencias();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.modoOscuro, isTrue);
    });

    test('Permite limpiar el mensaje de error', () async {
      repository.simularErrorLectura = true;

      await viewModel.cargarPreferencias();

      viewModel.limpiarError();

      expect(viewModel.errorMessage, isNull);
    });
  });
}
