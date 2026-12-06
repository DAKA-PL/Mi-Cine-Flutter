import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'peliculas_view_model.dart';

class PeliculasScreen extends StatefulWidget {
  const PeliculasScreen({super.key});

  @override
  State<PeliculasScreen> createState() => _PeliculasScreenState();
}

class _PeliculasScreenState extends State<PeliculasScreen> {
  final TextEditingController _buscarController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PeliculasViewModel>().cargarPeliculas();
    });
  }

  @override
  void dispose() {
    _buscarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PeliculasViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de películas'),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/peliculas/nueva');
        },
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _buscarController,
              decoration: InputDecoration(
                hintText: 'Buscar por título...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _buscarController.clear();
                    vm.buscarPeliculas('');
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: vm.buscarPeliculas,
            ),
          ),

          Expanded(child: _contenido(vm)),
        ],
      ),
    );
  }

  Widget _contenido(PeliculasViewModel vm) {
    switch (vm.estado) {
      case PeliculasEstado.inicial:
      case PeliculasEstado.carga:
        return const Center(child: CircularProgressIndicator());

      case PeliculasEstado.vacio:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.movie_outlined, size: 70),
              const SizedBox(height: 16),
              Text(
                vm.busqueda.isEmpty
                    ? 'Todavía no hay películas'
                    : 'No se encontraron películas',
              ),
            ],
          ),
        );

      case PeliculasEstado.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off, size: 65, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  vm.error ?? 'Ocurrió un error',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: vm.reintentar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        );

      case PeliculasEstado.datos:
        return RefreshIndicator(
          onRefresh: vm.cargarPeliculas,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            itemCount: vm.peliculas.length,
            itemBuilder: (context, index) {
              final pelicula = vm.peliculas[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),

                  leading: SizedBox(
                    width: 55,
                    height: 75,
                    child:
                        pelicula.posterUrl != null &&
                            pelicula.posterUrl!.isNotEmpty
                        ? Image.network(
                            pelicula.posterUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) {
                              return const Icon(Icons.movie, size: 40);
                            },
                          )
                        : const Icon(Icons.movie, size: 40),
                  ),

                  title: Text(
                    pelicula.titulo,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Text(
                    '${pelicula.anio ?? "Año no disponible"}\n'
                    '${pelicula.director}',
                  ),

                  trailing: const Icon(Icons.chevron_right),

                  onTap: () {
                    context.push('/peliculas/detalle/${pelicula.id}');
                  },
                ),
              );
            },
          ),
        );
    }
  }
}
