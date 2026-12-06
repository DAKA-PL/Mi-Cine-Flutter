
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/registro_genero_datasource.dart';
import '../../domain/entities/historial_pelicula.dart';
import '../../domain/entities/registro.dart';
import '../widgets/rating_stars.dart';
import '../widgets/registro_opcion.dart';

class EditarRegistroDialog extends StatefulWidget {
  final HistorialPelicula pelicula;

  final Future<bool> Function({
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) onActualizar;

  const EditarRegistroDialog({
    super.key,
    required this.pelicula,
    required this.onActualizar,
  });

  @override
  State<EditarRegistroDialog> createState() =>
      _EditarRegistroDialogState();
}

class _EditarRegistroDialogState
    extends State<EditarRegistroDialog> {
  static const Color rojo = Color(0xFFB3262D);
  static const Color rosa = Color(0xFFFFB3B5);

  late final RegistroGeneroDatasource _generoDatasource;

  List<RegistroOpcion> _generos = [];
  String? _generoId;

  late EstadoRegistro _estado;
  late int _calificacion;

  bool _cargando = true;
  bool _guardando = false;
  bool _errorCargaGeneros = false;

  String? _error;

  bool get _esOscuro =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _colorPrincipal => _esOscuro ? rosa : rojo;

  Color get _colorFondo => _esOscuro
      ? const Color(0xFF202020)
      : Colors.white;

  Color get _colorCampo => _esOscuro
      ? const Color(0xFF2C2C2C)
      : const Color(0xFFF9F9F9);

  Color get _colorTexto => _esOscuro
      ? Colors.white
      : const Color(0xFF202020);

  Color get _colorBorde => _esOscuro
      ? const Color(0xFF666666)
      : const Color(0xFFBBBBBB);

  @override
  void initState() {
    super.initState();

    final cliente = Supabase.instance.client;
    _generoDatasource = RegistroGeneroDatasource(cliente);

    _generoId = widget.pelicula.generoId;
    _estado = widget.pelicula.estado;
    _calificacion = widget.pelicula.calificacion ?? 0;

    _cargarGeneros();
  }

  // Cargar los géneros disponibles.
  Future<void> _cargarGeneros() async {
    try {
      final resultado =
          await _generoDatasource.obtenerGeneros();

      if (!mounted) return;

      setState(() {
        _generos = resultado;
        _cargando = false;
        _errorCargaGeneros = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'No se pudieron cargar los géneros.';
        _cargando = false;
        _errorCargaGeneros = true;
      });
    }
  }

  // Guardar utilizando el callback del ViewModel.
  Future<void> _guardar() async {
    if (_guardando || _cargando || _errorCargaGeneros) {
      return;
    }

    if (_generoId == null ||
        !_generos.any((g) => g.id == _generoId)) {
      setState(() {
        _error = 'Debes seleccionar un género.';
      });
      return;
    }

    if (_estado == EstadoRegistro.vista &&
        (_calificacion < 1 || _calificacion > 5)) {
      setState(() {
        _error = 'Debes seleccionar entre 1 y 5 estrellas.';
      });
      return;
    }

    setState(() {
      _guardando = true;
      _error = null;
    });

    try {
      final actualizado = await widget.onActualizar(
        generoId: _generoId!,
        estado: _estado,
        calificacion: _estado == EstadoRegistro.vista
            ? _calificacion
            : null,
      );

      if (!mounted) return;

      if (actualizado) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _error =
              'No se pudo confirmar la actualización. '
              'Revisa los datos e intenta nuevamente.';
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'No se pudo actualizar el registro.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final generoDisponible =
        _generos.any((g) => g.id == _generoId);

    return AlertDialog(
      backgroundColor: _colorFondo,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),

      title: Text(
        'Editar registro',
        style: TextStyle(
          color: _colorPrincipal,
          fontWeight: FontWeight.bold,
        ),
      ),

      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título de la película.
              Text(
                widget.pelicula.titulo,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _colorTexto,
                ),
              ),

              const SizedBox(height: 20),

              if (_cargando)
                Center(
                  child: CircularProgressIndicator(
                    color: _colorPrincipal,
                  ),
                )
              else ...[
                // Género.
                Text(
                  'Género',
                  style: TextStyle(
                    color: _colorTexto,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: generoDisponible
                      ? _generoId
                      : null,
                  isExpanded: true,
                  dropdownColor: _colorCampo,
                  style: TextStyle(color: _colorTexto),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: _colorCampo,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: _colorBorde,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: _colorPrincipal,
                        width: 2,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: _generos.map((genero) {
                    return DropdownMenuItem<String>(
                      value: genero.id,
                      child: Text(
                        genero.nombre,
                        style: TextStyle(color: _colorTexto),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: _guardando
                      ? null
                      : (valor) {
                          setState(() {
                            _generoId = valor;
                            _error = null;
                          });
                        },
                ),

                const SizedBox(height: 20),

                // Estado.
                Text(
                  'Estado',
                  style: TextStyle(
                    color: _colorTexto,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                SegmentedButton<EstadoRegistro>(
                  segments: const [
                    ButtonSegment(
                      value: EstadoRegistro.pendiente,
                      label: Text('Pendiente'),
                    ),
                    ButtonSegment(
                      value: EstadoRegistro.vista,
                      label: Text('Vista'),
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
                            ? rojo
                            : _colorCampo;
                      },
                    ),
                    side: WidgetStatePropertyAll(
                      BorderSide(color: _colorBorde),
                    ),
                  ),
                  onSelectionChanged: _guardando
                      ? null
                      : (valores) {
                          setState(() {
                            _estado = valores.first;
                            _error = null;
                          });
                        },
                ),

                // Calificación.
                if (_estado == EstadoRegistro.vista) ...[
                  const SizedBox(height: 20),

                  Text(
                    'Calificación',
                    style: TextStyle(
                      color: _colorTexto,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  RatingStars(
                    valor: _calificacion,
                    habilitado: !_guardando,
                    onChanged: (valor) {
                      setState(() {
                        _calificacion = valor;
                        _error = null;
                      });
                    },
                  ),
                ],
              ],

              // Errores y validaciones.
              if (_error != null) ...[
                const SizedBox(height: 16),

                Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),

                if (_errorCargaGeneros) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _cargando = true;
                        _error = null;
                      });
                      _cargarGeneros();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: _guardando
              ? null
              : () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(
            foregroundColor: _colorPrincipal,
          ),
          child: const Text('Cancelar'),
        ),

        FilledButton(
          onPressed:
              _guardando || _cargando || _errorCargaGeneros
                  ? null
                  : _guardar,
          style: FilledButton.styleFrom(
            backgroundColor: rojo,
            foregroundColor: Colors.white,
          ),
          child: Text(
            _guardando ? 'Guardando...' : 'Actualizar',
          ),
        ),
      ],
    );
  }
}
