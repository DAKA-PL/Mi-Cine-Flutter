
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/registro_genero_datasource.dart';
import '../../domain/entities/registro.dart';
import '../widgets/agregar_genero_dialog.dart';
import '../widgets/registro_opcion.dart';
import 'form_registro_view.dart';

class RegistroGenerosConector extends StatefulWidget {
  final Future<bool> Function({
    required String titulo,
    required String generoId,
    required EstadoRegistro estado,
    int? calificacion,
  }) onGuardar;

  const RegistroGenerosConector({
    super.key,
    required this.onGuardar,
  });

  @override
  State<RegistroGenerosConector> createState() =>
      _RegistroGenerosConectorState();
}

class _RegistroGenerosConectorState
    extends State<RegistroGenerosConector> {
  late final RegistroGeneroDatasource _datasource;

  List<RegistroOpcion> _generos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    _datasource = RegistroGeneroDatasource(
      Supabase.instance.client,
    );

    _cargarGeneros();
  }

  // Consultar los géneros reales de Supabase.
  Future<void> _cargarGeneros() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final resultado =
          await _datasource.obtenerGeneros();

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

  // Abrir la ventana y crear el género.
  Future<RegistroOpcion?> _abrirAgregarGenero() async {
    RegistroOpcion? generoCreado;

    final resultado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AgregarGeneroDialog(
          onGuardar: (nombre) async {
            generoCreado =
                await _datasource.agregarGenero(nombre);
          },
        );
      },
    );

    if (resultado == true) {
      return generoCreado;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mi Cine'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Color(0xFFB3262D),
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(_error!),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _cargarGeneros,
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        const Color(0xFFB3262D),
                  ),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return FormRegistroView(
      generos: _generos,
      onAgregarGenero: _abrirAgregarGenero,
      onGuardar: widget.onGuardar,
    );
  }
}
