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
  static const Color _rojo = Color(0xFFB3262D);
  static const Color _blanco = Color(0xFFFFFFFF);
  static const Color _negro = Color(0xFF000000);

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombreController;
  late final TextEditingController _descripcionController;

  bool _guardando = false;
  String? _error;

  bool get _esEdicion => widget.genero != null;

  bool get _modoOscuro => Theme.of(context).brightness == Brightness.dark;

  Color get _colorPrincipal => _modoOscuro ? const Color(0xFFFFB3B5) : _rojo;

  Color get _colorFondo => _modoOscuro ? const Color(0xFF202020) : _blanco;

  Color get _colorCampo => _modoOscuro ? const Color(0xFF292929) : _blanco;

  Color get _colorTexto => _modoOscuro ? _blanco : _negro;

  Color get _colorSecundario =>
      _modoOscuro ? const Color(0xFFBDBDBD) : const Color(0xFF666666);

  Color get _colorBorde =>
      _modoOscuro ? const Color(0xFF757575) : const Color(0xFFBDBDBD);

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

  InputDecoration _decoracionCampo({
    required String etiqueta,
    required String ejemplo,
    required IconData icono,
  }) {
    return InputDecoration(
      labelText: etiqueta,
      hintText: ejemplo,
      prefixIcon: Icon(icono),
      prefixIconColor: _colorSecundario,

      filled: true,
      fillColor: _colorCampo,

      labelStyle: TextStyle(color: _colorSecundario),

      floatingLabelStyle: TextStyle(color: _colorPrincipal),

      hintStyle: TextStyle(color: _colorSecundario),

      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _colorBorde),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _colorPrincipal, width: 2),
      ),

      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _colorBorde),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _colorPrincipal),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _colorPrincipal, width: 2),
      ),

      errorStyle: TextStyle(color: _colorPrincipal),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_guardando,

      child: AlertDialog(
        backgroundColor: _colorFondo,
        surfaceTintColor: Colors.transparent,

        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),

        title: Row(
          children: [
            Icon(
              Icons.movie_creation_outlined,
              color: _colorPrincipal,
              size: 28,
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                _esEdicion ? 'Editar género' : 'Nuevo género',
                style: TextStyle(
                  color: _colorPrincipal,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        content: SizedBox(
          width: 400,

          child: SingleChildScrollView(
            child: Form(
              key: _formKey,

              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  Text(
                    _esEdicion
                        ? 'Actualiza los datos del género.'
                        : 'Completa los datos del nuevo género.',
                    style: TextStyle(fontSize: 14, color: _colorSecundario),
                  ),

                  const SizedBox(height: 24),

                  TextFormField(
                    controller: _nombreController,
                    enabled: !_guardando,

                    textCapitalization: TextCapitalization.sentences,

                    textInputAction: TextInputAction.next,

                    cursorColor: _colorPrincipal,

                    style: TextStyle(color: _colorTexto),

                    decoration: _decoracionCampo(
                      etiqueta: 'Nombre del género',
                      ejemplo: 'Ej. Acción',
                      icono: Icons.movie_outlined,
                    ),

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Ingresa el nombre del género.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _descripcionController,
                    enabled: !_guardando,
                    maxLines: 3,

                    textCapitalization: TextCapitalization.sentences,

                    cursorColor: _colorPrincipal,

                    style: TextStyle(color: _colorTexto),

                    decoration: _decoracionCampo(
                      etiqueta: 'Descripción (opcional)',
                      ejemplo: 'Escribe una descripción',
                      icono: Icons.description_outlined,
                    ),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: _modoOscuro
                            ? const Color(0xFF492329)
                            : const Color(0xFFFDEBEC),

                        borderRadius: BorderRadius.circular(12),
                      ),

                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Icon(Icons.error_outline, color: _colorPrincipal),

                          const SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(color: _colorPrincipal),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _rojo,
                      foregroundColor: _blanco,

                      minimumSize: const Size(0, 48),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),

                    onPressed: _guardando ? null : _guardar,

                    child: _guardando
                        ? SizedBox(
                            width: 20,
                            height: 20,

                            child: CircularProgressIndicator(
                              color: _colorPrincipal,
                              strokeWidth: 2,
                              semanticsLabel: 'Guardando género',
                            ),
                          )
                        : const Text('Guardar'),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _colorPrincipal,

                      side: BorderSide(color: _colorPrincipal),

                      minimumSize: const Size(0, 48),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),

                    onPressed: _guardando
                        ? null
                        : () => Navigator.of(context).pop(),

                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
