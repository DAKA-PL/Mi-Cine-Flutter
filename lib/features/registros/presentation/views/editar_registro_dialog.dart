
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/registro_genero_datasource.dart';
import '../../data/datasources/registro_remote_datasource.dart';
import '../../data/repositories/registro_repository_impl.dart';
import '../../domain/entities/historial_pelicula.dart';
import '../../domain/entities/registro.dart';
import '../widgets/rating_stars.dart';
import '../widgets/registro_opcion.dart';

class EditarRegistroDialog extends StatefulWidget {
  final HistorialPelicula pelicula;

  const EditarRegistroDialog({
    super.key,
    required this.pelicula,
  });

  @override
  State<EditarRegistroDialog> createState() =>
      _EditarRegistroDialogState();
}

class _EditarRegistroDialogState
    extends State<EditarRegistroDialog> {
  static const rojo = Color(0xFFB3262D);

  late final RegistroGeneroDatasource _generoDatasource;
  late final RegistroRepositoryImpl _repository;

  List<RegistroOpcion> _generos = [];
  String? _generoId;

  late EstadoRegistro _estado;
  late int _calificacion;

  bool _cargando = true;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    final cliente = Supabase.instance.client;

    _generoDatasource = RegistroGeneroDatasource(cliente);
    _repository = RegistroRepositoryImpl(
      RegistroRemoteDataSource(cliente),
    );

    _generoId = widget.pelicula.generoId;
    _estado = widget.pelicula.estado;
    _calificacion = widget.pelicula.calificacion ?? 0;

    _cargarGeneros();
  }

  Future<void> _cargarGeneros() async {
    try {
      final resultado =
          await _generoDatasource.obtenerGeneros();

      if (!mounted) return;

      setState(() {
        _generos = resultado;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'No se pudieron cargar los géneros.';
        _cargando = false;
      });
    }
  }

  Future<void> _guardar() async {
    if (_guardando) return;

    if (_generoId == null ||
        !_generos.any((g) => g.id == _generoId)) {
      setState(() {
        _error = 'Debes seleccionar un género.';
      });
      return;
    }

    if (_estado == EstadoRegistro.vista &&
        _calificacion == 0) {
      setState(() {
        _error =
            'Debes seleccionar entre 1 y 5 estrellas.';
      });
      return;
    }

    setState(() {
      _guardando = true;
      _error = null;
    });

    try {
      await _repository.actualizarRegistro(
        id: widget.pelicula.registroId,
        peliculaId: widget.pelicula.peliculaId,
        generoId: _generoId!,
        estado: _estado,
        calificacion: _estado == EstadoRegistro.vista
            ? _calificacion
            : null,
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'No se pudo actualizar el registro.';
      });
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final generoDisponible =
        _generos.any((g) => g.id == _generoId);

    return AlertDialog(
      title: const Text(
        'Editar registro',
        style: TextStyle(color: rojo),
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                widget.pelicula.titulo,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              if (_cargando)
                const Center(
                  child: CircularProgressIndicator(
                    color: rojo,
                  ),
                )
              else ...[
                const Text('Género'),
                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: generoDisponible
                      ? _generoId
                      : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: _generos.map((genero) {
                    return DropdownMenuItem<String>(
                      value: genero.id,
                      child: Text(genero.nombre),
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
                const Text('Estado'),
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
                  onSelectionChanged: _guardando
                      ? null
                      : (valores) {
                          setState(() {
                            _estado = valores.first;
                            _error = null;
                          });
                        },
                ),

                if (_estado == EstadoRegistro.vista) ...[
                  const SizedBox(height: 20),
                  const Text('Calificación'),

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

              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: const TextStyle(color: rojo),
                ),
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
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _guardando || _cargando ||
                  _error == 'No se pudieron cargar los géneros.'
              ? null
              : _guardar,
          style: FilledButton.styleFrom(
            backgroundColor: rojo,
          ),
          child: Text(
            _guardando ? 'Guardando...' : 'Actualizar',
          ),
        ),
      ],
    );
  }
}
