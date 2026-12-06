
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Autenticación.
import '../../features/auth/data/supabase_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/auth_view_model.dart';

// Películas.
import '../../features/peliculas/data/supabase_pelicula_repository.dart';
import '../../features/peliculas/domain/pelicula_repository.dart';
import '../../features/peliculas/presentation/peliculas_view_model.dart';

// Ajustes.
import '../../features/ajustes/presentation/providers/ajustes_providers.dart';

class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Cliente de Supabase.
        Provider<SupabaseClient>(
          create: (_) => Supabase.instance.client,
        ),

        // Repositorio de autenticación.
        Provider<AuthRepository>(
          create: (context) => SupabaseAuthRepository(
            context.read<SupabaseClient>(),
          ),
        ),

        // ViewModel de autenticación.
        ChangeNotifierProvider<AuthViewModel>(
          create: (context) => AuthViewModel(
            context.read<AuthRepository>(),
          ),
        ),

        // Repositorio de películas.
        Provider<PeliculaRepository>(
          create: (context) => SupabasePeliculaRepository(
            context.read<SupabaseClient>(),
          ),
        ),

        // ViewModel de películas.
        ChangeNotifierProvider<PeliculasViewModel>(
          create: (context) => PeliculasViewModel(
            context.read<PeliculaRepository>(),
          ),
        ),

        // Proveedores globales de Ajustes.
        ...AjustesProviders.providers,
      ],

      child: child,
    );
  }
}
