import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/repositories/genero_repository.dart';
import '../screens/generos_screen.dart';
import '../viewmodels/genero_view_model.dart';

class GenerosRoutes {
  GenerosRoutes._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: '/generos',
      name: 'generos',
      builder: (context, state) {
        return ChangeNotifierProvider<GeneroViewModel>(
          create: (context) =>
              GeneroViewModel(context.read<GeneroRepository>()),
          child: const GenerosScreen(),
        );
      },
    ),
  ];
}
