
import 'package:go_router/go_router.dart';

// Navegación inferior.
import '../widgets/mi_cine_bottom_nav.dart';

// Autenticación.
import '../../features/auth/presentation/auth_view_model.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/auth_home_screen.dart';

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

      // Protección de rutas según la sesión.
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
        // LOGIN: fuera de la barra inferior.
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) =>
              const LoginScreen(),
        ),

        // REGISTRO DE USUARIO.
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) =>
              const RegisterScreen(),
        ),

        // NAVEGACIÓN PRINCIPAL: 4 SECCIONES.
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
