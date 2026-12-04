import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/ajustes_repository_impl.dart';
import '../../domain/repositories/ajustes_repository.dart';
import '../viewmodels/ajustes_view_model.dart';

class AjustesProviders {
  AjustesProviders._();

  static List<SingleChildWidget> get providers => [
    Provider<SharedPreferencesAsync>(create: (_) => SharedPreferencesAsync()),

    Provider<AjustesRepository>(
      create: (context) =>
          AjustesRepositoryImpl(context.read<SharedPreferencesAsync>()),
    ),

    ChangeNotifierProvider<AjustesViewModel>(
      lazy: false,
      create: (context) =>
          AjustesViewModel(context.read<AjustesRepository>())
            ..cargarPreferencias(),
    ),
  ];
}
