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
  static const Color _rojo = Color(0xFFB3262D);
  static const Color _blanco = Color(0xFFFFFFFF);
  static const Color _grisClaro = Color(0xFFF5F5F5);
  static const Color _negro = Color(0xFF000000);

  bool get _modoOscuro => Theme.of(context).brightness == Brightness.dark;

  Color get _colorPrincipal => _modoOscuro ? const Color(0xFFFFB3B5) : _rojo;

  Color get _colorFondo => _modoOscuro ? const Color(0xFF121212) : _grisClaro;

  Color get _colorTarjeta => _modoOscuro ? const Color(0xFF202020) : _blanco;

  Color get _colorTexto => _modoOscuro ? _blanco : _negro;

  Color get _colorSecundario =>
      _modoOscuro ? const Color(0xFFBDBDBD) : const Color(0xFF666666);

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
          backgroundColor: _colorTarjeta,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Eliminar género',
            style: TextStyle(
              color: _colorPrincipal,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            '¿Estás seguro de que deseas eliminar "${genero.nombre}"?',
            style: TextStyle(color: _colorTexto),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: _colorPrincipal),
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _rojo,
                foregroundColor: _blanco,
              ),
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
      backgroundColor: _colorFondo,

      appBar: AppBar(
        backgroundColor: _colorTarjeta,
        foregroundColor: _colorPrincipal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Mis géneros',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar géneros',
            onPressed: ocupado ? null : () => viewModel.cargarGeneros(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (viewModel.isSaving) const LinearProgressIndicator(color: _rojo),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tus géneros registrados',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _colorTexto,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Organiza y administra tus géneros de películas.',
                    style: TextStyle(fontSize: 14, color: _colorSecundario),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _rojo,
                        foregroundColor: _blanco,
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: ocupado || viewModel.errorMessage != null
                          ? null
                          : () => _abrirFormulario(),
                      icon: const Icon(Icons.add),
                      label: const Text('Agregar género'),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(child: _buildBody(viewModel)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(GeneroViewModel viewModel) {
    if (viewModel.isLoading) {
      return const LoadingView(message: 'Cargando géneros...');
    }

    if (viewModel.errorMessage != null) {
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
      color: _colorPrincipal,
      backgroundColor: _colorTarjeta,
      onRefresh: viewModel.cargarGeneros,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: viewModel.generos.length,
        separatorBuilder: (context, index) {
          return const SizedBox(height: 12);
        },
        itemBuilder: (context, index) {
          final genero = viewModel.generos[index];

          return _buildGeneroCard(genero, viewModel.isSaving);
        },
      ),
    );
  }

  Widget _buildGeneroCard(Genero genero, bool ocupado) {
    return Card(
      color: _colorTarjeta,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.movie_creation_outlined,
                  color: _colorPrincipal,
                  size: 30,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        genero.nombre,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: _colorTexto,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        genero.descripcion?.isNotEmpty == true
                            ? genero.descripcion!
                            : 'Sin descripción',
                        style: TextStyle(fontSize: 14, color: _colorSecundario),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Divider(
              color: _modoOscuro
                  ? const Color(0xFF424242)
                  : const Color(0xFFDDDDDD),
            ),

            const SizedBox(height: 8),

            Align(
              alignment: Alignment.centerRight,

              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.end,

                children: [
                  OutlinedButton.icon(
                    style: _estiloBotonSecundario(),
                    onPressed: ocupado
                        ? null
                        : () => _abrirFormulario(genero: genero),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Editar'),
                  ),

                  OutlinedButton.icon(
                    style: _estiloBotonSecundario(),
                    onPressed: ocupado ? null : () => _eliminarGenero(genero),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Eliminar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ButtonStyle _estiloBotonSecundario() {
    return OutlinedButton.styleFrom(
      foregroundColor: _colorPrincipal,
      side: BorderSide(color: _colorPrincipal),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      minimumSize: const Size(0, 44),
    );
  }
}
