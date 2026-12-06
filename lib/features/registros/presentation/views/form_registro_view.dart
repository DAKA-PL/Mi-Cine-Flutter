
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/registro.dart';
import '../widgets/rating_stars.dart';
import '../widgets/registro_opcion.dart';

class FormRegistroView extends StatefulWidget {
  final List<RegistroOpcion> generos;

  final Future<bool> Function({
    required String titulo,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) onGuardar;

  final Future<RegistroOpcion?> Function()? onAgregarGenero;

  const FormRegistroView({
    super.key,
    required this.generos,
    required this.onGuardar,
    this.onAgregarGenero,
  });

  @override
  State<FormRegistroView> createState() =>
      _FormRegistroViewState();
}

class _FormRegistroViewState extends State<FormRegistroView> {
  static const Color rojoPrincipal = Color(0xFFB3262D);
  static const Color rosaOscuro = Color(0xFFFFB3B5);

  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();

  final List<RegistroOpcion> _generosAdicionales = [];

  String? _generoId;
  EstadoRegistro _estado = EstadoRegistro.pendiente;
  int _calificacion = 0;

  bool _guardando = false;
  bool _agregandoGenero = false;
  bool _intentoGuardar = false;

  String? _errorCalificacion;

  bool get _esOscuro =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _colorPrincipal =>
      _esOscuro ? rosaOscuro : rojoPrincipal;

  Color get _colorFondo =>
      _esOscuro
          ? const Color(0xFF121212)
          : const Color(0xFFF5F5F5);

  Color get _colorTarjeta =>
      _esOscuro
          ? const Color(0xFF202020)
          : Colors.white;

  Color get _colorTexto =>
      _esOscuro ? Colors.white : Colors.black87;

  Color get _colorSecundario =>
      _esOscuro
          ? const Color(0xFFBDBDBD)
          : const Color(0xFF666666);

  Color get _colorBorde =>
      _esOscuro
          ? const Color(0xFF555555)
          : const Color(0xFFCCCCCC);

  List<RegistroOpcion> get _generosDisponibles {
    final opciones = <String, RegistroOpcion>{};

    for (final genero in widget.generos) {
      opciones[genero.id] = genero;
    }

    for (final genero in _generosAdicionales) {
      opciones[genero.id] = genero;
    }

    return opciones.values.toList();
  }

  @override
  void dispose() {
    _tituloController.dispose();
    super.dispose();
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _agregarGenero() async {
    if (widget.onAgregarGenero == null ||
        _guardando ||
        _agregandoGenero) {
      return;
    }

    setState(() => _agregandoGenero = true);

    try {
      final nuevoGenero = await widget.onAgregarGenero!();

      if (!mounted) return;

      if (nuevoGenero != null) {
        setState(() {
          _generosAdicionales.add(nuevoGenero);
          _generoId = nuevoGenero.id;
        });

        _formKey.currentState?.validate();
      }
    } catch (_) {
      if (!mounted) return;

      _mostrarMensaje('No se pudo agregar el género.');
    } finally {
      if (mounted) {
        setState(() => _agregandoGenero = false);
      }
    }
  }

  Future<void> _guardar() async {
    if (_guardando || _agregandoGenero) return;

    setState(() {
      _intentoGuardar = true;
      _errorCalificacion = null;
    });

    final formularioValido =
        _formKey.currentState?.validate() ?? false;

    if (!formularioValido) return;

    if (_estado == EstadoRegistro.vista &&
        _calificacion == 0) {
      setState(() {
        _errorCalificacion =
            'Debes calificar la película si está vista.';
      });
      return;
    }

    setState(() => _guardando = true);

    try {
      final guardado = await widget.onGuardar(
        titulo: _tituloController.text.trim(),
        generoId: _generoId!,
        estado: _estado,
        calificacion:
            _estado == EstadoRegistro.vista
                ? _calificacion
                : null,
      );

      if (!mounted) return;

      if (guardado) {
        _mostrarMensaje('Película guardada correctamente.');

        if (!mounted) return;

        context.go('/');
      } else {
        _mostrarMensaje('No se pudo guardar la película.');
      }
    } catch (_) {
      if (!mounted) return;

      _mostrarMensaje('Ocurrió un error al guardar.');
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  InputDecoration _decoracion({
    required String pista,
    IconData? icono,
  }) {
    return InputDecoration(
      hintText: pista,
      hintStyle: TextStyle(color: _colorSecundario),
      prefixIcon: icono == null
          ? null
          : Icon(icono, color: _colorPrincipal),
      filled: true,
      fillColor: _colorTarjeta,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _colorBorde),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _colorBorde),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: _colorPrincipal,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.error,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.error,
          width: 2,
        ),
      ),
    );
  }

  Widget _tituloCampo(String titulo) {
    return Text(
      titulo,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: _colorTexto,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final generos = _generosDisponibles;

    final generoSeleccionado = generos.any(
      (genero) => genero.id == _generoId,
    )
        ? _generoId
        : null;

    return Scaffold(
      backgroundColor: _colorFondo,
      appBar: AppBar(
        backgroundColor: _colorTarjeta,
        foregroundColor: _colorPrincipal,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_movies_outlined),
            SizedBox(width: 8),
            Text(
              'Mi Cine',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),

      body: Form(
        key: _formKey,
        autovalidateMode: _intentoGuardar
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Agregar película',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: _colorPrincipal,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Completa la información de tu película.',
              style: TextStyle(color: _colorSecundario),
            ),

            const SizedBox(height: 28),

            // TÍTULO
            _tituloCampo('Título de la película *'),

            const SizedBox(height: 10),

            TextFormField(
              controller: _tituloController,
              enabled: !_guardando,
              style: TextStyle(color: _colorTexto),
              cursorColor: _colorPrincipal,
              textCapitalization:
                  TextCapitalization.sentences,
              decoration: _decoracion(
                pista: 'Nombre de la película',
                icono: Icons.movie_outlined,
              ),
              validator: (valor) {
                if (valor == null ||
                    valor.trim().isEmpty) {
                  return 'Debes escribir el título de la película.';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),

            // GÉNERO
            _tituloCampo('Género *'),

            const SizedBox(height: 10),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(generoSeleccionado),
                    initialValue: generoSeleccionado,
                    isExpanded: true,
                    dropdownColor: _colorTarjeta,
                    style: TextStyle(color: _colorTexto),
                    decoration: _decoracion(
                      pista: 'Seleccionar género',
                      icono: Icons.category_outlined,
                    ),
                    items: generos.map((genero) {
                      return DropdownMenuItem<String>(
                        value: genero.id,
                        child: Text(
                          genero.nombre,
                          style: TextStyle(
                            color: _colorTexto,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged:
                        _guardando || _agregandoGenero
                            ? null
                            : (valor) {
                                setState(() {
                                  _generoId = valor;
                                });
                              },
                    validator: (_) {
                      if (_generoId == null ||
                          _generoId!.isEmpty) {
                        return 'Debes seleccionar un género.';
                      }
                      return null;
                    },
                  ),
                ),

                const SizedBox(width: 8),

                OutlinedButton.icon(
                  onPressed:
                      _guardando || _agregandoGenero
                          ? null
                          : widget.onAgregarGenero == null
                              ? null
                              : _agregarGenero,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _colorPrincipal,
                    side: BorderSide(
                      color: _colorPrincipal,
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar'),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ESTADO
            _tituloCampo('Estado de la película'),

            const SizedBox(height: 12),

            SegmentedButton<EstadoRegistro>(
              segments: const [
                ButtonSegment(
                  value: EstadoRegistro.pendiente,
                  label: Text('Pendiente'),
                  icon: Icon(Icons.schedule),
                ),
                ButtonSegment(
                  value: EstadoRegistro.vista,
                  label: Text('Vista'),
                  icon: Icon(Icons.check_circle_outline),
                ),
              ],
              selected: {_estado},
              style: ButtonStyle(
                foregroundColor:
                    WidgetStateProperty.resolveWith<Color>(
                  (states) {
                    return states.contains(
                      WidgetState.selected,
                    )
                        ? Colors.white
                        : _colorPrincipal;
                  },
                ),
                backgroundColor:
                    WidgetStateProperty.resolveWith<Color>(
                  (states) {
                    return states.contains(
                      WidgetState.selected,
                    )
                        ? rojoPrincipal
                        : _colorTarjeta;
                  },
                ),
                side: WidgetStatePropertyAll(
                  BorderSide(color: _colorBorde),
                ),
              ),
              onSelectionChanged: _guardando
                  ? null
                  : (seleccion) {
                      setState(() {
                        _estado = seleccion.first;
                        _errorCalificacion = null;
                      });
                    },
            ),

            // CALIFICACIÓN
            if (_estado == EstadoRegistro.vista) ...[
              const SizedBox(height: 26),

              _tituloCampo('Calificación'),

              const SizedBox(height: 8),

              RatingStars(
                valor: _calificacion,
                habilitado: !_guardando,
                onChanged: (valor) {
                  setState(() {
                    _calificacion = valor;
                    _errorCalificacion = null;
                  });
                },
              ),

              if (_errorCalificacion != null)
                Text(
                  _errorCalificacion!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
            ],

            const SizedBox(height: 35),

            // GUARDAR
            FilledButton.icon(
              onPressed:
                  _guardando || _agregandoGenero
                      ? null
                      : _guardar,
              style: FilledButton.styleFrom(
                backgroundColor: rojoPrincipal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _guardando
                    ? 'Guardando...'
                    : 'Guardar película',
              ),
            ),

            const SizedBox(height: 12),

            // CANCELAR
            OutlinedButton(
              onPressed: _guardando
                  ? null
                  : () => context.go('/'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _colorPrincipal,
                padding: const EdgeInsets.all(16),
                side: BorderSide(
                  color: _colorPrincipal,
                ),
              ),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
