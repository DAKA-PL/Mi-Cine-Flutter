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
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}