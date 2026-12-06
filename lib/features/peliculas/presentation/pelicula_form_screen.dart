import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../domain/pelicula.dart';
import 'peliculas_view_model.dart';

class PeliculaFormScreen extends StatefulWidget {
  final String? peliculaId;
  final String userId;

  const PeliculaFormScreen({super.key, this.peliculaId, required this.userId});

  @override
  State<PeliculaFormScreen> createState() => _PeliculaFormScreenState();
}

class _PeliculaFormScreenState extends State<PeliculaFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _tituloController = TextEditingController();
  final _directorController = TextEditingController();
  final _sinopsisController = TextEditingController();
  final _anioController = TextEditingController();
  final _posterController = TextEditingController();

  bool _cargando = false;
  String? _error;

  bool get _esEdicion => widget.peliculaId != null;

  @override
  void initState() {
    super.initState();

    if (_esEdicion) {
      _cargarPelicula();
    }
  }

  Future<void> _cargarPelicula() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final pelicula = await context.read<PeliculasViewModel>().obtenerDetalle(
        widget.peliculaId!,
      );

      if (!mounted) return;

      if (pelicula.userId != widget.userId) {
        throw Exception('No puedes editar una película de otro usuario.');
      }

      _tituloController.text = pelicula.titulo;
      _directorController.text = pelicula.director;
      _sinopsisController.text = pelicula.sinopsis;
      _anioController.text = pelicula.anio?.toString() ?? '';
      _posterController.text = pelicula.posterUrl ?? '';
    } catch (e) {
      if (!mounted) return;

      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<PeliculasViewModel>();

    if (vm.guardando) return;

    final pelicula = Pelicula(
      id: widget.peliculaId ?? '',
      titulo: _tituloController.text.trim(),
      director: _directorController.text.trim(),
      sinopsis: _sinopsisController.text.trim(),
      anio: int.tryParse(_anioController.text.trim()),
      posterUrl: _posterController.text.trim().isEmpty
          ? null
          : _posterController.text.trim(),
      userId: widget.userId,
    );

    final guardado = _esEdicion
        ? await vm.editarPelicula(pelicula)
        : await vm.agregarPelicula(pelicula);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          guardado
              ? _esEdicion
                    ? 'Película actualizada correctamente'
                    : 'Película registrada correctamente'
              : vm.error ?? 'No se pudo guardar la película',
        ),
      ),
    );

    if (guardado) {
      context.pop();
    }
  }

  String? _validarTexto(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Este campo es obligatorio';
    }

    return null;
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _directorController.dispose();
    _sinopsisController.dispose();
    _anioController.dispose();
    _posterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PeliculasViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar película' : 'Agregar película'),
      ),

      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),

                    const SizedBox(height: 16),

                    ElevatedButton.icon(
                      onPressed: _cargarPelicula,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Icon(Icons.movie_creation_outlined, size: 80),

                  const SizedBox(height: 25),

                  TextFormField(
                    controller: _tituloController,
                    enabled: !vm.guardando,
                    decoration: const InputDecoration(
                      labelText: 'Título',
                      prefixIcon: Icon(Icons.movie),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validarTexto,
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _directorController,
                    enabled: !vm.guardando,
                    decoration: const InputDecoration(
                      labelText: 'Director (opcional)',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _anioController,
                    enabled: !vm.guardando,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Año de estreno (opcional)',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return null;
                      }

                      final anio = int.tryParse(valor.trim());

                      if (anio == null ||
                          anio < 1888 ||
                          anio > DateTime.now().year + 5) {
                        return 'Ingrese un año válido';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _sinopsisController,
                    enabled: !vm.guardando,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Descripción (opcional)',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _posterController,
                    enabled: !vm.guardando,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'URL de imagen (opcional)',
                      prefixIcon: Icon(Icons.image),
                      border: OutlineInputBorder(),
                    ),
                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return null;
                      }

                      final uri = Uri.tryParse(valor.trim());

                      if (uri == null ||
                          uri.host.isEmpty ||
                          (uri.scheme != 'http' && uri.scheme != 'https')) {
                        return 'Ingrese una URL válida';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 25),

                  FilledButton.icon(
                    onPressed: vm.guardando ? null : _guardar,
                    icon: vm.guardando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),

                    label: Text(
                      vm.guardando
                          ? 'Guardando...'
                          : _esEdicion
                          ? 'Guardar cambios'
                          : 'Registrar película',
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
