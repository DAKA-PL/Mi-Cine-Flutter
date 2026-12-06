import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/repositories/genero_repository.dart';
import '../viewmodels/genero_selector_view_model.dart';

class GeneroSelector extends StatelessWidget {
  final String? generoId;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  const GeneroSelector({
    super.key,
    required this.generoId,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          GeneroSelectorViewModel(context.read<GeneroRepository>())
            ..cargarCatalogo(),
      child: Consumer<GeneroSelectorViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading ||
              viewModel.errorMessage != null ||
              viewModel.isEmpty) {
            return FormField<String>(
              validator: (_) {
                return 'El catálogo de géneros no está disponible.';
              },
              builder: (field) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (viewModel.isLoading)
                      const LoadingView(message: 'Cargando géneros...')
                    else if (viewModel.errorMessage != null)
                      ErrorView(
                        message: viewModel.errorMessage!,
                        onRetry: () => viewModel.cargarCatalogo(),
                      )
                    else
                      const EmptyView(
                        message: 'No hay géneros disponibles.',
                        icon: Icons.movie_outlined,
                      ),
                    if (field.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          field.errorText!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          }

          final existeGenero = viewModel.generos.any(
            (genero) => genero.id == generoId,
          );

          return DropdownButtonFormField<String>(
            key: ValueKey(existeGenero ? generoId : null),
            initialValue: existeGenero ? generoId : null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Género',
              prefixIcon: Icon(Icons.movie_outlined),
              border: OutlineInputBorder(),
            ),
            hint: const Text('Selecciona un género'),
            items: viewModel.generos.map((genero) {
              return DropdownMenuItem<String>(
                value: genero.id,
                child: Text(genero.nombre, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: enabled ? onChanged : null,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Selecciona un género.';
              }

              return null;
            },
          );
        },
      ),
    );
  }
}
