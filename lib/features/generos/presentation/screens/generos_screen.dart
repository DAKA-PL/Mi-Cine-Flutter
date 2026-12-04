import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../viewmodels/genero_view_model.dart';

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

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<GeneroViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis géneros'),
        actions: [
          IconButton(
            tooltip: 'Actualizar géneros',
            onPressed: viewModel.isLoading || viewModel.isSaving
                ? null
                : () => viewModel.cargarGeneros(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(viewModel),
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

    if (viewModel.isEmpty) {
      return const EmptyView(
        message: 'No hay géneros registrados.',
        icon: Icons.movie_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.cargarGeneros,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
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
            ),
          );
        },
      ),
    );
  }
}
