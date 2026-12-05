
import 'package:flutter/material.dart';

import '../../domain/entities/registro.dart';
import '../widgets/rating_stars.dart';
import '../widgets/registro_opcion.dart';

class FormRegistroView extends StatefulWidget {
  final List<RegistroOpcion> generos;

  // Devuelve true solo cuando se confirma el guardado.
  final Future<bool> Function({
    required String titulo,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) onGuardar;

  // Función que conectaremos con Supabase.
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
  static const Color rojoOscuro = Color(0xFF8F1D25);
  static const Color fondo = Color(0xFFF5F5F5);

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

      _mostrarMensaje(
        'No se pudo agregar el género.',
      );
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
        _mostrarMensaje(
          'Película guardada correctamente.',
        );
        Navigator.of(context).pop(true);
      } else {
        _mostrarMensaje(
          'No se pudo guardar la película.',
        );
      }
    } catch (_) {
      if (!mounted) return;

      _mostrarMensaje(
        'Ocurrió un error al guardar.',
      );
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
      prefixIcon:
          icono == null ? null : Icon(icono),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: rojoPrincipal,
          width: 2,
        ),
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
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: rojoOscuro,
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
            const Text(
              'Agregar película',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: rojoPrincipal,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Completa la información de tu película.',
              style: TextStyle(color: Colors.black54),
            ),

            const SizedBox(height: 28),

            // TÍTULO
            const Text(
              'Título de la película *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            TextFormField(
              controller: _tituloController,
              enabled: !_guardando,
              textCapitalization:
                  TextCapitalization.sentences,
              decoration: _decoracion(
                pista: 'Nombre de la película',
                icono: Icons.movie_outlined,
              ),
              validator: (valor) {
                if (valor == null ||
                    valor.trim().isEmpty) {
                  return 'Debes escribir el título '
                      'de la película.';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),

            // GÉNERO
            const Text(
              'Género *',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(generoSeleccionado),
                    initialValue: generoSeleccionado,
                    isExpanded: true,
                    decoration: _decoracion(
                      pista: 'Seleccionar género',
                      icono: Icons.category_outlined,
                    ),
                    items: generos.map((genero) {
                      return DropdownMenuItem<String>(
                        value: genero.id,
                        child: Text(
                          genero.nombre,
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
                    foregroundColor: rojoPrincipal,
                    side: const BorderSide(
                      color: rojoPrincipal,
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar'),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ESTADO
            const Text(
              'Estado de la película',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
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
                  icon: Icon(
                    Icons.check_circle_outline,
                  ),
                ),
              ],
              selected: {_estado},
              style: ButtonStyle(
                foregroundColor:
                    WidgetStateProperty.resolveWith(
                  (states) {
                    return states.contains(
                            WidgetState.selected)
                        ? Colors.white
                        : rojoPrincipal;
                  },
                ),
                backgroundColor:
                    WidgetStateProperty.resolveWith(
                  (states) {
                    return states.contains(
                            WidgetState.selected)
                        ? rojoPrincipal
                        : Colors.white;
                  },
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
              const Text(
                'Calificación',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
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
                    color: Theme.of(context)
                        .colorScheme
                        .error,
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
                  : () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: rojoPrincipal,
                padding: const EdgeInsets.all(16),
                side: const BorderSide(
                  color: rojoPrincipal,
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
