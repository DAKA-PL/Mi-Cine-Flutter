import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_view_model.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/auth_home_screen.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create(AuthViewModel authViewModel) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authViewModel,

      redirect: (context, state) {
        final isAuthenticated =
            authViewModel.isAuthenticated;

        final isLogin =
            state.matchedLocation == '/login';

        final isRegister =
            state.matchedLocation == '/register';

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
        GoRoute(
          path: '/',
          name: 'home',
          builder: (context, state) =>
              const AuthHomeScreen(),
        ),

        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) =>
              const LoginScreen(),
        ),

        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) =>
              const RegisterScreen(),
        ),
      ],
    );
  }
}