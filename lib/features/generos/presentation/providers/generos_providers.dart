import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/services/genero_service.dart';
import '../../data/repositories/genero_repository_impl.dart';
import '../../domain/repositories/genero_repository.dart';

class GenerosProviders {
  GenerosProviders._();

  static List<SingleChildWidget> get providers => [
    Provider<GeneroService>(
      create: (context) => GeneroService(context.read<SupabaseClient>()),
    ),

    Provider<GeneroRepository>(
      create: (context) => GeneroRepositoryImpl(context.read<GeneroService>()),
    ),
  ];
}
