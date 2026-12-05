import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/genero.dart';
import '../viewmodels/genero_view_model.dart';
import '../widgets/genero_form_dialog.dart';

class GenerosScreen extends StatefulWidget {
  const GenerosScreen({super.key});

  @override
  State<GenerosScreen> createState() => _GenerosScreenState();
}

class _GenerosScreenState extends State<GenerosScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<GeneroViewModel>().cargarGeneros();
    });
  }

  Future<void> _abrirFormulario({Genero? genero}) async {
    final viewModel = context.read<GeneroViewModel>();

    final resultado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return ChangeNotifierProvider.value(
          value: viewModel,
          child: GeneroFormDialog(genero: genero),
        );
      },
    );

    if (!mounted) return;

    if (resultado == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            genero == null
                ? 'Género creado correctamente.'
                : 'Género actualizado correctamente.',
          ),
        ),
      );
    }
  }

  Future<void> _eliminarGenero(Genero genero) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar género'),
          content: Text(
            '¿Estás seguro de que deseas eliminar "${genero.nombre}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmado != true) return;

    final viewModel = context.read<GeneroViewModel>();

    final resultado = await viewModel.eliminarGenero(genero.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resultado
              ? 'Género eliminado correctamente.'
              : viewModel.errorMessage ?? 'No se pudo eliminar el género.',
        ),
      ),
    );

    if (!resultado) {
      viewModel.limpiarError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GeneroViewModel>();

    final ocupado = viewModel.isLoading || viewModel.isSaving;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis géneros'),
        actions: [
          IconButton(
            tooltip: 'Actualizar géneros',
            onPressed: ocupado ? null : () => viewModel.cargarGeneros(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: Column(
        children: [
          if (viewModel.isSaving) const LinearProgressIndicator(),

          Expanded(child: _buildBody(viewModel)),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        tooltip: 'Agregar género',
        onPressed: ocupado || viewModel.errorMessage != null
            ? null
            : () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(GeneroViewModel viewModel) {
    if (viewModel.isLoading) {
      return const LoadingView(message: 'Cargando géneros...');
    }

    if (viewModel.errorMessage != null && viewModel.generos.isEmpty) {
      return ErrorView(
        message: viewModel.errorMessage!,
        onRetry: () => viewModel.cargarGeneros(),
      );
    }

    if (viewModel.generos.isEmpty) {
      return const EmptyView(
        message: 'No hay géneros registrados.',
        icon: Icons.movie_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.cargarGeneros,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: viewModel.generos.length,
        separatorBuilder: (context, index) {
          return const SizedBox(height: 8);
        },
        itemBuilder: (context, index) {
          final genero = viewModel.generos[index];

          return Card(
            child: ListTile(
              leading: const Icon(Icons.movie_outlined),
              title: Text(genero.nombre),
              subtitle: Text(
                genero.descripcion?.isNotEmpty == true
                    ? genero.descripcion!
                    : 'Sin descripción',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Editar género',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: viewModel.isSaving
                        ? null
                        : () => _abrirFormulario(genero: genero),
                  ),
                  IconButton(
                    tooltip: 'Eliminar género',
                    icon: Icon(
                      Icons.delete_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: viewModel.isSaving
                        ? null
                        : () => _eliminarGenero(genero),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
