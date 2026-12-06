
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/historial_remote_datasource.dart';
import '../../data/datasources/registro_remote_datasource.dart';
import '../../data/repositories/registro_repository_impl.dart';
import '../../domain/entities/historial_pelicula.dart';
import '../../domain/entities/registro.dart';
import '../viewmodels/historial_viewmodel.dart';
import 'editar_registro_dialog.dart';

// Pantalla principal: proporciona el ViewModel.
class HistorialRegistrosView extends StatelessWidget {
  const HistorialRegistrosView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final cliente = Supabase.instance.client;

        return HistorialViewModel(
          HistorialRemoteDatasource(cliente),
          repository: RegistroRepositoryImpl(
            RegistroRemoteDataSource(cliente),
          ),
        )..cargarHistorial();
      },
      child: const _HistorialContenido(),
    );
  }
}

// Contenido visual del historial.
class _HistorialContenido extends StatefulWidget {
  const _HistorialContenido();

  @override
  State<_HistorialContenido> createState() =>
      _HistorialContenidoState();
}

class _HistorialContenidoState
    extends State<_HistorialContenido> {
  static const Color rojo = Color(0xFFB3262D);
  static const Color dorado = Color(0xFFD6A32B);
  static const Color rosaOscuro = Color(0xFFFFB3B5);

  bool get _esOscuro =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _colorPrincipal => _esOscuro ? rosaOscuro : rojo;

  Color get _colorFondo => _esOscuro
      ? const Color(0xFF121212)
      : const Color(0xFFF5F5F5);

  Color get _colorTarjeta => _esOscuro
      ? const Color(0xFF202020)
      : Colors.white;

  Color get _colorTexto => _esOscuro
      ? Colors.white
      : const Color(0xFF212121);

  Color get _colorSecundario => _esOscuro
      ? const Color(0xFFBDBDBD)
      : const Color(0xFF666666);

  Color get _colorBorde => _esOscuro
      ? const Color(0xFF505050)
      : const Color(0xFFCCCCCC);


  String _filtro = 'todas';
  String _busqueda = '';
  bool _mostrarBuscador = false;
  final TextEditingController _busquedaController = TextEditingController();
  final Set<String> _eliminandoIds = {};

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  // Actualizar el historial mediante el ViewModel.
  Future<void> _recargar() async {
    await context
        .read<HistorialViewModel>()
        .cargarHistorial();
  }

  // Formatear fecha a hora local.
  String _formatearFecha(DateTime fecha) {
    final local = fecha.toLocal();

    String dosDigitos(int numero) =>
        numero.toString().padLeft(2, '0');

    return '${dosDigitos(local.day)}/'
        '${dosDigitos(local.month)}/'
        '${local.year} '
        '${dosDigitos(local.hour)}:'
        '${dosDigitos(local.minute)}';
  }

  // Mostrar estrellas de calificación.
  Widget _estrellas(int calificacion) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (indice) {
        return Icon(
          indice < calificacion
              ? Icons.star_rounded
              : Icons.star_border_rounded,
          color: dorado,
          size: 24,
        );
      }),
    );
  }

  // Abrir la ventana de edición.
  Future<void> _editarRegistro(
    HistorialPelicula pelicula,
  ) async {
    final viewModel = context.read<HistorialViewModel>();

    
    final actualizado = await showDialog<bool>(
      context: context,
      builder: (_) => EditarRegistroDialog(
        pelicula: pelicula,
        onActualizar: ({
          required String generoId,
          required EstadoRegistro estado,
          int? calificacion,
        }) {
          return viewModel.actualizarRegistro(
            id: pelicula.registroId,
            peliculaId: pelicula.peliculaId,
            generoId: generoId,
            estado: estado,
            calificacion: calificacion,
          );
        },
      ),
    );

    if (!mounted) return;

    if (actualizado == true) {
      await viewModel.actualizarHistorial();

      if (!mounted) return;

      if (viewModel.estado == EstadoHistorial.error) {
        _mostrarMensaje(
          'Se solicitó la actualización, '
          'pero no se pudo recargar el historial.',
        );
      } else {
        _mostrarMensaje(
          'Historial actualizado correctamente.',
        );
      }
    }
  }

  // Eliminar mediante el HistorialViewModel.
  Future<void> _eliminarRegistro(
    HistorialPelicula pelicula,
  ) async {
    if (_eliminandoIds.contains(pelicula.registroId)) {
      return;
    }

    // Confirmar antes de eliminar.
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _colorTarjeta,
          surfaceTintColor: Colors.transparent,
          title: Text(
            'Eliminar registro',
            style: TextStyle(color: _colorTexto),
          ),
          content: Text(
            '¿Deseas eliminar "${pelicula.titulo}" '
            'de tu historial?\n\n'
            'Esta acción no se puede deshacer.\n\n'
            'La película seguirá existiendo '
            'en el catálogo.',
            style: TextStyle(color: _colorSecundario),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              style: TextButton.styleFrom(
                foregroundColor: _colorPrincipal,
              ),
              child: const Text('Cancelar'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: rojo,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(
                Icons.delete_outline,
              ),
              label: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmar != true) return;

    final viewModel = context.read<HistorialViewModel>();

    setState(() {
      _eliminandoIds.add(pelicula.registroId);
    });

    try {
      // La pantalla ya no elimina directamente
      // con el Repository.
      final eliminado = await viewModel.eliminarRegistro(
        pelicula.registroId,
      );

      if (!mounted) return;

      if (eliminado) {
        _mostrarMensaje(
          'Registro eliminado del historial.',
        );
      } else {
        _mostrarMensaje(
          viewModel.mensajeError ??
              'No se pudo eliminar el registro.',
        );
      }
    } catch (_) {
      if (!mounted) return;

      _mostrarMensaje(
        'Ocurrió un error al eliminar el registro.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _eliminandoIds.remove(pelicula.registroId);
        });
      }
    }
  }

  // Mostrar mensajes informativos.
  void _mostrarMensaje(String mensaje) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Mostrar la tarjeta de cada película.
  Widget _tarjeta(HistorialPelicula pelicula) {
    final vista =
        pelicula.estado == EstadoRegistro.vista;

    final eliminando =
        _eliminandoIds.contains(pelicula.registroId);

    return Card(
      color: _colorTarjeta,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nombre, género y estado.
            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.movie_outlined,
                  color: _colorPrincipal,
                  size: 30,
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        pelicula.titulo,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _colorTexto,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pelicula.generoNombre,
                        style: TextStyle(
                          color: _colorSecundario,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Chip(
                  label: Text(
                    vista ? 'Vista' : 'Pendiente',
                  ),
                  backgroundColor: vista
                      ? (_esOscuro
                          ? const Color(0xFF254734)
                          : const Color(0xFFE4F3E8))
                      : (_esOscuro
                          ? const Color(0xFF55401D)
                          : const Color(0xFFF2EBDD)),
                  labelStyle: TextStyle(
                    color: vista
                        ? (_esOscuro
                            ? const Color(0xFFB7E8C7)
                            : const Color(0xFF286D3C))
                        : (_esOscuro
                            ? const Color(0xFFFFDFA0)
                            : const Color(0xFF85631B)),
                  ),
                  side: BorderSide.none,
                ),
              ],
            ),

            // Calificación de la película.
            if (vista &&
                pelicula.calificacion != null) ...[
              const SizedBox(height: 12),
              _estrellas(pelicula.calificacion!),
            ],

            Divider(height: 24, color: _colorBorde),

            // Fecha del registro.
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  color: _colorSecundario,
                  size: 16,
                ),
                const SizedBox(width: 7),
                Text(
                  _formatearFecha(
                    pelicula.fechaRegistro,
                  ),
                  style: TextStyle(
                    color: _colorSecundario,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Botones Editar y Eliminar.
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  // Botón Editar.
                  OutlinedButton.icon(
                    onPressed: eliminando
                        ? null
                        : () => _editarRegistro(pelicula),
                    icon: const Icon(
                      Icons.edit_outlined,
                    ),
                    label: const Text('Editar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _colorPrincipal,
                      side: BorderSide(
                        color: _colorPrincipal,
                      ),
                    ),
                  ),

                  // Botón Eliminar.
                  OutlinedButton.icon(
                    onPressed: eliminando
                        ? null
                        : () => _eliminarRegistro(pelicula),
                    icon: eliminando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.delete_outline,
                          ),
                    label: Text(
                      eliminando
                          ? 'Eliminando...'
                          : 'Eliminar',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _colorPrincipal,
                      side: BorderSide(
                        color: _colorPrincipal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Mensaje cuando no hay datos o existe un error.
  Widget _mensaje(
    IconData icono,
    String titulo,
    String descripcion, {
    bool mostrarReintentar = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icono,
              size: 54,
              color: _colorPrincipal,
            ),

            const SizedBox(height: 14),

            Text(
              titulo,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _colorTexto,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              descripcion,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _colorSecundario,
              ),
            ),

            if (mostrarReintentar) ...[
              const SizedBox(height: 18),

              FilledButton.icon(
                onPressed: _recargar,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
                style: FilledButton.styleFrom(
                  backgroundColor: rojo,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Escuchar los cambios del ViewModel.
    final viewModel = context.watch<HistorialViewModel>();

    // Combinar búsqueda por título con el filtro de estado.
    final filtradasPorEstado = viewModel.filtrarPorEstado(_filtro);
    final consulta = _busqueda.trim().toLowerCase();
    final filtradas = consulta.isEmpty
        ? filtradasPorEstado
        : filtradasPorEstado.where((pelicula) {
            return pelicula.titulo.toLowerCase().contains(consulta);
          }).toList();

    return Scaffold(
      backgroundColor: _colorFondo,

      appBar: AppBar(
        backgroundColor: _colorTarjeta,
        foregroundColor: _colorPrincipal,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Mi historial',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: _mostrarBuscador ? 'Cerrar búsqueda' : 'Buscar películas',
            icon: Icon(_mostrarBuscador ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _mostrarBuscador = !_mostrarBuscador;
                if (!_mostrarBuscador) {
                  _busquedaController.clear();
                  _busqueda = '';
                }
              });
            },
          ),
          IconButton(
            onPressed: _recargar,
            tooltip: 'Actualizar historial',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              'Tus películas guardadas',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _colorTexto,
              ),
            ),
          ),

          // Campo de búsqueda activado desde la lupa.
          if (_mostrarBuscador)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: _busquedaController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: TextStyle(color: _colorTexto),
                cursorColor: _colorPrincipal,
                onChanged: (valor) => setState(() => _busqueda = valor),
                decoration: InputDecoration(
                  hintText: 'Buscar película por título',
                  hintStyle: TextStyle(color: _colorSecundario),
                  prefixIcon: Icon(Icons.search, color: _colorPrincipal),
                  suffixIcon: _busqueda.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar búsqueda',
                          icon: Icon(Icons.clear, color: _colorSecundario),
                          onPressed: () {
                            _busquedaController.clear();
                            setState(() => _busqueda = '');
                          },
                        ),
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
                    borderSide: BorderSide(color: _colorPrincipal, width: 2),
                  ),
                ),
              ),
            ),

          // Filtros.
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'todas',
                  label: Text('Todas'),
                ),
                ButtonSegment(
                  value: 'vista',
                  label: Text('Vistas'),
                ),
                ButtonSegment(
                  value: 'pendiente',
                  label: Text('Pendientes'),
                ),
              ],
              selected: {_filtro},
              showSelectedIcon: false,

              style: ButtonStyle(
                foregroundColor:
                    WidgetStateProperty.resolveWith(
                  (estados) {
                    return estados.contains(
                      WidgetState.selected,
                    )
                        ? Colors.white
                        : _colorPrincipal;
                  },
                ),

                backgroundColor:
                    WidgetStateProperty.resolveWith(
                  (estados) {
                    return estados.contains(
                      WidgetState.selected,
                    )
                        ? rojo
                        : _colorTarjeta;
                  },
                ),
                side: WidgetStatePropertyAll(
                  BorderSide(color: _colorBorde),
                ),
              ),

              onSelectionChanged: (seleccion) {
                setState(() {
                  _filtro = seleccion.first;
                });
              },
            ),
          ),

          // Lista de películas gestionada por el ViewModel.
          Expanded(
            child: Builder(
              builder: (context) {
                if (viewModel.estado ==
                        EstadoHistorial.inicial ||
                    viewModel.estado ==
                        EstadoHistorial.cargando) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: _colorPrincipal,
                    ),
                  );
                }

                if (viewModel.estado ==
                    EstadoHistorial.error) {
                  return _mensaje(
                    Icons.error_outline,
                    'No se pudo cargar el historial',
                    viewModel.mensajeError ??
                        'Comprueba tu conexión.',
                    mostrarReintentar: true,
                  );
                }

                if (filtradas.isEmpty) {
                  return _mensaje(
                    Icons.movie_filter_outlined,
                    'No hay películas para mostrar',
                    viewModel.peliculas.isEmpty
                        ? 'Agrega una película para comenzar.'
                        : consulta.isNotEmpty
                            ? 'No hay resultados para "$_busqueda". '
                                'Prueba con otro título o cambia el filtro.'
                            : 'No hay películas en este estado.',
                  );
                }

                return RefreshIndicator(
                  color: _colorPrincipal,
                  onRefresh: _recargar,
                  child: ListView.separated(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: filtradas.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, indice) =>
                        _tarjeta(filtradas[indice]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
