
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/services/secure_session_storage.dart';
import 'core/providers/app_providers.dart';
import 'core/router/app_router.dart';
import 'core/constants/app_constants.dart';

import 'features/auth/presentation/auth_view_model.dart';
import 'features/ajustes/presentation/viewmodels/ajustes_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.anonKey,
    authOptions: FlutterAuthClientOptions(
      localStorage: SecureSessionStorage(),
    ),
  );

  runApp(const MiCineApp());
}

class MiCineApp extends StatelessWidget {
  const MiCineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppProviders(
      child: _MiCineAppView(),
    );
  }
}

class _MiCineAppView extends StatefulWidget {
  const _MiCineAppView();

  @override
  State<_MiCineAppView> createState() =>
      _MiCineAppViewState();
}

class _MiCineAppViewState extends State<_MiCineAppView> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();

    _router = AppRouter.create(
      context.read<AuthViewModel>(),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Escucha los cambios realizados desde Ajustes.
    final ajustes = context.watch<AjustesViewModel>();

    const rojoPrincipal = Color(0xFFB3262D);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,

      // Tema claro de Mi-Cine.
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: rojoPrincipal,
          brightness: Brightness.light,
        ),
      ),

      // Tema oscuro de Mi-Cine.
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: ColorScheme.fromSeed(
          seedColor: rojoPrincipal,
          brightness: Brightness.dark,
        ),
      ),

      // Cambia automáticamente según la preferencia.
      themeMode: ajustes.modoOscuro
          ? ThemeMode.dark
          : ThemeMode.light,
    );
  }
}
