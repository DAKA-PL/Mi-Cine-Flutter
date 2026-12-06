
import 'package:flutter/material.dart';

class AgregarGeneroDialog extends StatefulWidget {
  final Future<void> Function(String nombre) onGuardar;

  const AgregarGeneroDialog({
    super.key,
    required this.onGuardar,
  });

  @override
  State<AgregarGeneroDialog> createState() =>
      _AgregarGeneroDialogState();
}

class _AgregarGeneroDialogState
    extends State<AgregarGeneroDialog> {
  static const rojoPrincipal = Color(0xFFB3262D);

  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();

  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _guardando = true;
      _error = null;
    });

    try {
      await widget.onGuardar(
        _nombreController.text.trim(),
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error is ArgumentError ||
                error is StateError
            ? error.toString()
            : 'No se pudo guardar el género.';
      });
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar género'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nombreController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Nombre del género',
                hintText: 'Ej. Terror',
                border: OutlineInputBorder(),
              ),
              validator: (valor) {
                if (valor == null ||
                    valor.trim().isEmpty) {
                  return 'Debes escribir el nombre del género.';
                }
                return null;
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: rojoPrincipal,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _guardando
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _guardando ? null : _guardar,
          style: FilledButton.styleFrom(
            backgroundColor: rojoPrincipal,
          ),
          child: Text(
            _guardando ? 'Guardando...' : 'Agregar',
          ),
        ),
      ],
    );
  }
}
