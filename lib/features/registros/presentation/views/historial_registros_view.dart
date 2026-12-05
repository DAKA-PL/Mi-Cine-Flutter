
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/historial_remote_datasource.dart';
import '../../domain/entities/historial_pelicula.dart';
import '../../domain/entities/registro.dart';

class HistorialRegistrosView extends StatefulWidget {
  const HistorialRegistrosView({super.key});

  @override
  State<HistorialRegistrosView> createState() =>
      _HistorialRegistrosViewState();
}

class _HistorialRegistrosViewState
    extends State<HistorialRegistrosView> {
  static const Color rojo = Color(0xFFB3262D);
  static const Color fondo = Color(0xFFF5F5F5);
  static const Color dorado = Color(0xFFD6A32B);

  late final HistorialRemoteDatasource _datasource;
  late Future<List<HistorialPelicula>> _historialFuture;

  String _filtro = 'todas';

  @override
  void initState() {
    super.initState();

    _datasource = HistorialRemoteDatasource(
      Supabase.instance.client,
    );

    _historialFuture = _datasource.obtenerHistorial();
  }

  Future<void> _recargar() async {
    final consulta = _datasource.obtenerHistorial();

    setState(() {
      _historialFuture = consulta;
    });

    try {
      await consulta;
    } catch (_) {
      // FutureBuilder mostrará el error y permitirá reintentar.
    }
  }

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

  List<HistorialPelicula> _filtrar(
    List<HistorialPelicula> peliculas,
  ) {
    if (_filtro == 'vista') {
      return peliculas
          .where((p) => p.estado == EstadoRegistro.vista)
          .toList();
    }

    if (_filtro == 'pendiente') {
      return peliculas
          .where((p) => p.estado == EstadoRegistro.pendiente)
          .toList();
    }

    return peliculas;
  }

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

  Widget _tarjeta(HistorialPelicula pelicula) {
    final vista = pelicula.estado == EstadoRegistro.vista;

    return Card(
      color: Colors.white,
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.movie_outlined,
                  color: rojo,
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
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pelicula.generoNombre,
                        style: const TextStyle(
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(vista ? 'Vista' : 'Pendiente'),
                  backgroundColor: vista
                      ? const Color(0xFFE4F3E8)
                      : const Color(0xFFF2EBDD),
                  labelStyle: TextStyle(
                    color: vista
                        ? const Color(0xFF286D3C)
                        : const Color(0xFF85631B),
                  ),
                  side: BorderSide.none,
                ),
              ],
            ),
            if (vista && pelicula.calificacion != null) ...[
              const SizedBox(height: 12),
              _estrellas(pelicula.calificacion!),
            ],
            const Divider(height: 24),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  color: Colors.grey,
                  size: 16,
                ),
                const SizedBox(width: 7),
                Text(
                  _formatearFecha(
                    pelicula.fechaRegistro,
                  ),
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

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
            Icon(icono, size: 54, color: rojo),
            const SizedBox(height: 14),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              descripcion,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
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
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: rojo,
        title: const Text(
          'Mi historial',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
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
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              'Tus películas guardadas',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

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
                        : rojo;
                  },
                ),
                backgroundColor:
                    WidgetStateProperty.resolveWith(
                  (estados) {
                    return estados.contains(
                      WidgetState.selected,
                    )
                        ? rojo
                        : Colors.white;
                  },
                ),
              ),
              onSelectionChanged: (seleccion) {
                setState(() {
                  _filtro = seleccion.first;
                });
              },
            ),
          ),

          Expanded(
            child: FutureBuilder<List<HistorialPelicula>>(
              future: _historialFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: rojo,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return _mensaje(
                    Icons.error_outline,
                    'No se pudo cargar el historial',
                    'Comprueba tu conexión e intenta de nuevo.',
                    mostrarReintentar: true,
                  );
                }

                final todas = snapshot.data ?? [];
                final filtradas = _filtrar(todas);

                if (filtradas.isEmpty) {
                  return _mensaje(
                    Icons.movie_filter_outlined,
                    'No hay películas para mostrar',
                    todas.isEmpty
                        ? 'Agrega una película para comenzar.'
                        : 'No hay películas en este estado.',
                  );
                }

                return RefreshIndicator(
                  color: rojo,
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
