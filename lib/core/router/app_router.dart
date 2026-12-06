

import 'package:go_router/go_router.dart';

// Barra de navegación inferior.
import '../widgets/mi_cine_bottom_nav.dart';

// Autenticación.
import '../../features/auth/presentation/auth_view_model.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/auth_home_screen.dart';

// Películas.
import '../../features/peliculas/presentation/peliculas_screen.dart';
import '../../features/peliculas/presentation/pelicula_detail_screen.dart';
import '../../features/peliculas/presentation/pelicula_form_screen.dart';

// Registros e historial.
import '../../features/registros/presentation/views/registro_generos_conector.dart';
import '../../features/registros/presentation/views/historial_registros_view.dart';


// Ajustes.
import '../../features/ajustes/presentation/screens/ajustes_screen.dart';


class AppRouter {
  AppRouter._();

  static GoRouter create(AuthViewModel authViewModel) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authViewModel,

      // Mantener protegidas las pantallas privadas.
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
        // Pantallas públicas sin barra inferior.
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),

        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),

        // Navegación principal con cuatro pestañas.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return MiCineBottomNav(
              navigationShell: navigationShell,
            );
          },

          branches: [
            // 1. INICIO
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  name: 'home',
                  builder: (context, state) =>
                      const AuthHomeScreen(),

                  // Rutas del catálogo de películas.
                  routes: [
                    GoRoute(
                      path: 'peliculas',
                      name: 'peliculas',
                      builder: (context, state) =>
                          const PeliculasScreen(),

                      routes: [
                        GoRoute(
                          path: 'nueva',
                          name: 'nueva-pelicula',
                          builder: (context, state) =>
                              PeliculaFormScreen(
                            userId: authViewModel.user!.id,
                          ),
                        ),

                        GoRoute(
                          path: 'detalle/:id',
                          name: 'detalle-pelicula',
                          builder: (context, state) =>
                              PeliculaDetailScreen(
                            peliculaId:
                                state.pathParameters['id']!,
                            userId: authViewModel.user!.id,
                          ),
                        ),

                        GoRoute(
                          path: 'editar/:id',
                          name: 'editar-pelicula',
                          builder: (context, state) =>
                              PeliculaFormScreen(
                            peliculaId:
                                state.pathParameters['id']!,
                            userId: authViewModel.user!.id,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            // 2. AGREGAR PELÍCULA
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/registro-nuevo',
                  name: 'registroNuevo',
                  builder: (context, state) =>
                      const RegistroGenerosConector(),
                ),
              ],
            ),

            // 3. HISTORIAL
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/historial',
                  name: 'historial',
                  builder: (context, state) =>
                      const HistorialRegistrosView(),
                ),
              ],
            ),

           
// 4. AJUSTES
StatefulShellBranch(
  routes: [
    GoRoute(
      path: '/ajustes',
      name: 'ajustes',
      builder: (context, state) =>
          const AjustesScreen(),
    ),
  ],
),

          ],
        ),
      ],
    );
  }
}
