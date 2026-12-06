import 'package:go_router/go_router.dart';

import '../screens/ajustes_screen.dart';

class AjustesRoutes {
  AjustesRoutes._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: '/ajustes',
      name: 'ajustes',
      builder: (context, state) => const AjustesScreen(),
    ),
  ];
}
