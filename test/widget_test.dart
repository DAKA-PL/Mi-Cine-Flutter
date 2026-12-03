import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:mi_cine_flutter/core/router/app_router.dart';
import 'package:mi_cine_flutter/features/auth/domain/auth_repository.dart';
import 'package:mi_cine_flutter/features/auth/domain/auth_user.dart';
import 'package:mi_cine_flutter/features/auth/presentation/auth_view_model.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> get authStateChanges => Stream.empty();

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    return AuthUser(
      id: 'test-user',
      email: email,
      name: 'Usuario Prueba',
    );
  }

  @override
  Future<AuthUser?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return AuthUser(
      id: 'test-user',
      email: email,
      name: name,
    );
  }

  @override
  Future<void> signOut() async {}
}

Future<void> pumpTestApp(WidgetTester tester) async {
  final viewModel = AuthViewModel(FakeAuthRepository());
  final router = AppRouter.create(viewModel);

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    viewModel.dispose();
  });

  await tester.pumpWidget(
    ChangeNotifierProvider<AuthViewModel>.value(
      value: viewModel,
      child: MaterialApp.router(
        routerConfig: router,
      ),
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Mi Cine muestra la pantalla de inicio de sesión',
    (WidgetTester tester) async {
      await pumpTestApp(tester);

      expect(find.text('Mi Cine'), findsOneWidget);
      expect(find.text('Iniciar sesión'), findsWidgets);
      expect(find.byType(TextFormField), findsNWidgets(2));
    },
  );

  testWidgets(
    'El formulario vacío muestra errores de validación',
    (WidgetTester tester) async {
      await pumpTestApp(tester);

      await tester.tap(find.widgetWithText(
        FilledButton,
        'Iniciar sesión',
      ));

      await tester.pumpAndSettle();

      final fields = tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      );

      expect(fields.length, 2);

      final fieldStates = tester.stateList<FormFieldState<String>>(
        find.byType(TextFormField),
      );

      expect(
        fieldStates.every((state) => state.hasError),
        isTrue,
      );
    },
  );

  testWidgets(
    'El usuario puede navegar a la pantalla de registro',
    (WidgetTester tester) async {
      await pumpTestApp(tester);

      await tester.tap(
        find.textContaining('Regístrate'),
      );

      await tester.pumpAndSettle();

      expect(find.byType(TextFormField), findsNWidgets(4));
      expect(find.text('Registrarse'), findsWidgets);
    },
  );
}
