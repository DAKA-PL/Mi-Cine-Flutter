import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:mi_cine_flutter/features/generos/domain/entities/genero.dart';
import 'package:mi_cine_flutter/features/generos/domain/repositories/genero_repository.dart';
import 'package:mi_cine_flutter/features/generos/presentation/screens/generos_screen.dart';
import 'package:mi_cine_flutter/features/generos/presentation/viewmodels/genero_view_model.dart';
import 'package:mi_cine_flutter/features/generos/presentation/widgets/genero_form_dialog.dart';
import 'package:mi_cine_flutter/features/generos/presentation/widgets/genero_selector.dart';

import '../../fakes/fake_genero_repository.dart';

void main() {
  final generoInicial = Genero(
    id: 'genero-001',
    nombre: 'Acción',
    descripcion: 'Películas de acción.',
    usuarioId: 'usuario-prueba',
    createdAt: DateTime.utc(2026, 12, 4),
  );

  Widget crearPantalla(FakeGeneroRepository repository) {
    return ChangeNotifierProvider(
      create: (_) => GeneroViewModel(repository),
      child: const MaterialApp(home: GenerosScreen()),
    );
  }

  group('Pantalla de géneros', () {
    testWidgets('Muestra el estado vacío', (tester) async {
      await tester.pumpWidget(crearPantalla(FakeGeneroRepository()));

      await tester.pumpAndSettle();

      expect(find.text('No hay géneros registrados.'), findsOneWidget);
    });

    testWidgets('Muestra los géneros registrados', (tester) async {
      await tester.pumpWidget(
        crearPantalla(FakeGeneroRepository(generosIniciales: [generoInicial])),
      );

      await tester.pumpAndSettle();

      expect(find.text('Acción'), findsOneWidget);
      expect(find.text('Películas de acción.'), findsOneWidget);
    });

    testWidgets('Muestra el error y permite reintentar', (tester) async {
      final repository = FakeGeneroRepository(
        generosIniciales: [generoInicial],
      );

      repository.simularError = true;

      await tester.pumpWidget(crearPantalla(repository));

      await tester.pumpAndSettle();

      expect(find.text('Error simulado de conexión.'), findsOneWidget);

      expect(find.text('Reintentar'), findsOneWidget);

      repository.simularError = false;

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Acción'), findsOneWidget);
      expect(find.text('Error simulado de conexión.'), findsNothing);
    });
  });

  group('Formulario de géneros', () {
    testWidgets('Valida que el nombre sea obligatorio', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => GeneroViewModel(FakeGeneroRepository()),
          child: const MaterialApp(home: Scaffold(body: GeneroFormDialog())),
        ),
      );

      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Ingresa el nombre del género.'), findsOneWidget);
    });

    testWidgets('Carga los datos al editar un género', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => GeneroViewModel(
            FakeGeneroRepository(generosIniciales: [generoInicial]),
          ),
          child: MaterialApp(
            home: Scaffold(body: GeneroFormDialog(genero: generoInicial)),
          ),
        ),
      );

      expect(find.text('Editar género'), findsOneWidget);
      expect(find.text('Acción'), findsOneWidget);
      expect(find.text('Películas de acción.'), findsOneWidget);
    });
  });

  group('Selector de géneros', () {
    testWidgets('Valida que se seleccione un género', (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        Provider<GeneroRepository>.value(
          value: FakeGeneroRepository(generosIniciales: [generoInicial]),
          child: MaterialApp(
            home: Scaffold(
              body: Form(
                key: formKey,
                child: GeneroSelector(generoId: null, onChanged: (_) {}),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pumpAndSettle();

      expect(find.text('Selecciona un género.'), findsOneWidget);
    });

    testWidgets('Impide validar un catálogo vacío', (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        Provider<GeneroRepository>.value(
          value: FakeGeneroRepository(),
          child: MaterialApp(
            home: Scaffold(
              body: Form(
                key: formKey,
                child: GeneroSelector(generoId: null, onChanged: (_) {}),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No hay géneros disponibles.'), findsOneWidget);

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pumpAndSettle();

      expect(
        find.text('El catálogo de géneros no está disponible.'),
        findsOneWidget,
      );
    });
  });
}
