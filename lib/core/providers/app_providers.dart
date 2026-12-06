import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/supabase_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/auth_view_model.dart';

import '../../features/peliculas/data/supabase_pelicula_repository.dart';
import '../../features/peliculas/domain/pelicula_repository.dart';
import '../../features/peliculas/presentation/peliculas_view_model.dart';

class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SupabaseClient>(create: (_) => Supabase.instance.client),

        Provider<AuthRepository>(
          create: (context) =>
              SupabaseAuthRepository(context.read<SupabaseClient>()),
        ),

        ChangeNotifierProvider<AuthViewModel>(
          create: (context) => AuthViewModel(context.read<AuthRepository>()),
        ),

        Provider<PeliculaRepository>(
          create: (context) =>
              SupabasePeliculaRepository(context.read<SupabaseClient>()),
        ),

        ChangeNotifierProvider<PeliculasViewModel>(
          create: (context) =>
              PeliculasViewModel(context.read<PeliculaRepository>()),
        ),
      ],
      child: child,
    );
  }
}
