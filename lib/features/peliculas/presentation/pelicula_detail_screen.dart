import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../domain/pelicula.dart';
import 'peliculas_view_model.dart';

class PeliculaDetailScreen extends StatefulWidget {
  final String peliculaId;
  final String userId;

  const PeliculaDetailScreen({
    super.key,
    required this.peliculaId,
    required this.userId,
  });

  @override
  State<PeliculaDetailScreen> createState() => _PeliculaDetailScreenState();
}

class _PeliculaDetailScreenState extends State<PeliculaDetailScreen> {
  late Future<Pelicula> _detalle;

  @override
  void initState() {
    super.initState();
    _detalle = context.read<PeliculasViewModel>().obtenerDetalle(
      widget.peliculaId,
    );
  }

  void _recargar() {
    setState(() {
      _detalle = context.read<PeliculasViewModel>().obtenerDetalle(
        widget.peliculaId,
      );
    });
  }

  Future<void> _eliminar(Pelicula pelicula) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar película'),
        content: Text('¿Deseas eliminar "${pelicula.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    final vm = context.read<PeliculasViewModel>();

    final eliminado = await vm.eliminarPelicula(pelicula.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          eliminado
              ? 'Película eliminada correctamente'
              : vm.error ?? 'No se pudo eliminar la película',
        ),
      ),
    );

    if (eliminado) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PeliculasViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de película')),
      body: FutureBuilder<Pelicula>(
        future: _detalle,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 60),
                    const SizedBox(height: 16),
                    const Text(
                      'No se pudo cargar la película.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _recargar,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final pelicula = snapshot.data!;
          final esPropietario = pelicula.userId == widget.userId;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (pelicula.posterUrl != null && pelicula.posterUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    pelicula.posterUrl!,
                    height: 300,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.movie, size: 120),
                  ),
                )
              else
                const Icon(Icons.movie_outlined, size: 120),

              const SizedBox(height: 20),

              Text(
                pelicula.titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Director'),
                subtitle: Text(
                  pelicula.director.trim().isEmpty
                      ? 'No disponible'
                      : pelicula.director,
                ),
              ),

              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Año de estreno'),
                subtitle: Text(pelicula.anio?.toString() ?? 'No disponible'),
              ),

              const Divider(),

              const Text(
                'Descripción',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Text(
                pelicula.sinopsis.trim().isEmpty
                    ? 'No hay descripción disponible.'
                    : pelicula.sinopsis,
              ),

              const SizedBox(height: 25),

              if (esPropietario) ...[
                ElevatedButton.icon(
                  onPressed: vm.guardando
                      ? null
                      : () async {
                          await context.push(
                            '/peliculas/editar/${pelicula.id}',
                          );

                          if (!mounted) return;
                          _recargar();
                        },
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar película'),
                ),

                const SizedBox(height: 10),

                OutlinedButton.icon(
                  onPressed: vm.guardando ? null : () => _eliminar(pelicula),
                  icon: const Icon(Icons.delete),
                  label: const Text('Eliminar película'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],

              if (vm.guardando)
                const Center(child: CircularProgressIndicator()),
            ],
          );
        },
      ),
    );
  }
}
