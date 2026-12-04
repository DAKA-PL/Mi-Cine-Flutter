import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/genero.dart';
import '../viewmodels/genero_view_model.dart';

class GeneroFormDialog extends StatefulWidget {
  final Genero? genero;

  const GeneroFormDialog({super.key, this.genero});

  @override
  State<GeneroFormDialog> createState() => _GeneroFormDialogState();
}

class _GeneroFormDialogState extends State<GeneroFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombreController;
  late final TextEditingController _descripcionController;

  bool _guardando = false;
  String? _error;

  bool get _esEdicion => widget.genero != null;

  @override
  void initState() {
    super.initState();

    _nombreController = TextEditingController(
      text: widget.genero?.nombre ?? '',
    );

    _descripcionController = TextEditingController(
      text: widget.genero?.descripcion ?? '',
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando) return;

    if (!_formKey.currentState!.validate()) return;

    final viewModel = context.read<GeneroViewModel>();

    setState(() {
      _guardando = true;
      _error = null;
    });

    final nombre = _nombreController.text.trim();
    final descripcion = _descripcionController.text.trim();

    final resultado = _esEdicion
        ? await viewModel.actualizarGenero(
            id: widget.genero!.id,
            nombre: nombre,
            descripcion: descripcion.isEmpty ? null : descripcion,
          )
        : await viewModel.crearGenero(
            nombre: nombre,
            descripcion: descripcion.isEmpty ? null : descripcion,
          );

    if (!mounted) return;

    if (resultado) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _guardando = false;
        _error = viewModel.errorMessage ?? 'No se pudo guardar el género.';
      });

      viewModel.limpiarError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_guardando,
      child: AlertDialog(
        title: Text(_esEdicion ? 'Editar género' : 'Nuevo género'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nombreController,
                  enabled: !_guardando,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del género',
                    prefixIcon: Icon(Icons.movie_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa el nombre del género.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descripcionController,
                  enabled: !_guardando,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _guardando ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: _guardando ? null : _guardar,
            child: _guardando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      semanticsLabel: 'Guardando género',
                    ),
                  )
                : const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
