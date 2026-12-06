
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_view_model.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/auth_home_screen.dart';

import '../../features/peliculas/presentation/peliculas_screen.dart';
import '../../features/peliculas/presentation/pelicula_detail_screen.dart';
import '../../features/peliculas/presentation/pelicula_form_screen.dart';
// Pantalla de registros de películas.
import '../../features/registros/presentation/views/registro_generos_conector.dart';
import '../../features/registros/presentation/views/historial_registros_view.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create(AuthViewModel authViewModel) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authViewModel,

      redirect: (context, state) {
        final isAuthenticated = authViewModel.isAuthenticated;

        final isLogin = state.matchedLocation == '/login';

        final isRegister = state.matchedLocation == '/register';

        final isPublicRoute = isLogin || isRegister;

        if (!isAuthenticated && !isPublicRoute) {
          return '/login';
        }

        if (isAuthenticated && isPublicRoute) {
          return '/';
        }

        return null;
      },

      routes: [
        // Pantalla principal.
        GoRoute(
          path: '/',
          name: 'home',
          builder: (context, state) => const AuthHomeScreen(),
        ),

        // Iniciar sesión.
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),

        // Registrar usuario.
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),

        GoRoute(
          path: '/peliculas',
          name: 'peliculas',
          builder: (context, state) => const PeliculasScreen(),
        ),

        GoRoute(
          path: '/peliculas/nueva',
          name: 'nueva-pelicula',
          builder: (context, state) =>
              PeliculaFormScreen(userId: authViewModel.user!.id),
        ),

        GoRoute(
          path: '/peliculas/detalle/:id',
          name: 'detalle-pelicula',
          builder: (context, state) => PeliculaDetailScreen(
            peliculaId: state.pathParameters['id']!,
            userId: authViewModel.user!.id,
          ),
        ),

        GoRoute(
          path: '/peliculas/editar/:id',
          name: 'editar-pelicula',
          builder: (context, state) => PeliculaFormScreen(
            peliculaId: state.pathParameters['id']!,
            userId: authViewModel.user!.id,
          ),
        ),

        // Agregar película a Mi Cine.
        GoRoute(
          path: '/registro-nuevo',
          name: 'registroNuevo',
          builder: (context, state) =>
              const RegistroGenerosConector(),
        ),
        // Historial de registros.
        GoRoute(
          path: '/historial',
          name: 'historial',
          builder: (context, state) =>
          const HistorialRegistrosView(),
          ),
      ],
    );
  }
}
