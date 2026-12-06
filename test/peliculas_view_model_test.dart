import 'package:flutter_test/flutter_test.dart';

import 'package:mi_cine_flutter/features/peliculas/domain/pelicula.dart';
import 'package:mi_cine_flutter/features/peliculas/domain/pelicula_repository.dart';
import 'package:mi_cine_flutter/features/peliculas/presentation/peliculas_view_model.dart';

class FakePeliculaRepository implements PeliculaRepository {
  final List<Pelicula> peliculas = [];

  bool simularError = false;
  bool tieneRegistros = false;

  @override
  Future<List<Pelicula>> obtenerPeliculas() async {
    if (simularError) {
      throw Exception('Sin conexión');
    }

    return List.of(peliculas);
  }

  @override
  Future<Pelicula> obtenerPeliculaPorId(String id) async {
    return peliculas.firstWhere((p) => p.id == id);
  }

  @override
  Future<List<Pelicula>> buscarPeliculas(String titulo) async {
    if (simularError) {
      throw Exception('Sin conexión');
    }

    return peliculas
        .where((p) => p.titulo.toLowerCase().contains(titulo.toLowerCase()))
        .toList();
  }

  @override
  Future<void> agregarPelicula(Pelicula pelicula) async {
    peliculas.add(pelicula);
  }

  @override
  Future<void> editarPelicula(Pelicula pelicula) async {
    final index = peliculas.indexWhere((p) => p.id == pelicula.id);

    peliculas[index] = pelicula;
  }

  @override
  Future<void> eliminarPelicula(String id) async {
    if (await tieneRegistrosRelacionados(id)) {
      throw Exception('La película tiene registros relacionados.');
    }

    peliculas.removeWhere((p) => p.id == id);
  }

  @override
  Future<bool> tieneRegistrosRelacionados(String id) async {
    return tieneRegistros;
  }
}

void main() {
  late FakePeliculaRepository repository;
  late PeliculasViewModel vm;

  const pelicula = Pelicula(
    id: '1',
    titulo: 'Interstellar',
    director: 'Christopher Nolan',
    sinopsis: 'Un viaje por el espacio.',
    anio: 2014,
    userId: 'usuario-prueba',
  );

  setUp(() {
    repository = FakePeliculaRepository();
    vm = PeliculasViewModel(repository);
  });

  tearDown(() {
    vm.dispose();
  });

  test('Consultar películas correctamente', () async {
    repository.peliculas.add(pelicula);

    await vm.cargarPeliculas();

    expect(vm.estado, PeliculasEstado.datos);
    expect(vm.peliculas.length, 1);
    expect(vm.peliculas.first.titulo, 'Interstellar');
  });

  test('Mostrar estado de carga', () async {
    final solicitud = vm.cargarPeliculas();

    expect(vm.estado, PeliculasEstado.carga);

    await solicitud;
  });

  test('Mostrar estado vacío', () async {
    await vm.cargarPeliculas();

    expect(vm.estado, PeliculasEstado.vacio);
    expect(vm.peliculas, isEmpty);
  });

  test('Mostrar estado de error', () async {
    repository.simularError = true;

    await vm.cargarPeliculas();

    expect(vm.estado, PeliculasEstado.error);
    expect(vm.error, isNotNull);
  });

  test('Reintentar después de un error', () async {
    repository.simularError = true;

    await vm.cargarPeliculas();

    expect(vm.estado, PeliculasEstado.error);

    repository.simularError = false;
    repository.peliculas.add(pelicula);

    await vm.reintentar();

    expect(vm.estado, PeliculasEstado.datos);
    expect(vm.peliculas.length, 1);
  });

  test('Buscar películas por título', () async {
    repository.peliculas.add(pelicula);

    await vm.buscarPeliculas('inter');

    expect(vm.estado, PeliculasEstado.datos);
    expect(vm.peliculas.first.titulo, 'Interstellar');
  });

  test('Consultar detalle de una película', () async {
    repository.peliculas.add(pelicula);

    final detalle = await vm.obtenerDetalle('1');

    expect(detalle.titulo, 'Interstellar');
    expect(detalle.anio, 2014);
  });

  test('Registrar una película', () async {
    final resultado = await vm.agregarPelicula(pelicula);

    expect(resultado, isTrue);
    expect(vm.peliculas.length, 1);
  });

  test('Editar una película', () async {
    repository.peliculas.add(pelicula);

    const editada = Pelicula(
      id: '1',
      titulo: 'Interstellar',
      director: 'Christopher Nolan',
      sinopsis: 'Descripción actualizada.',
      anio: 2014,
      userId: 'usuario-prueba',
    );

    final resultado = await vm.editarPelicula(editada);

    expect(resultado, isTrue);
    expect(vm.peliculas.first.sinopsis, 'Descripción actualizada.');
  });

  test('Eliminar una película', () async {
    repository.peliculas.add(pelicula);

    final resultado = await vm.eliminarPelicula('1');

    expect(resultado, isTrue);
    expect(vm.peliculas, isEmpty);
    expect(vm.estado, PeliculasEstado.vacio);
  });

  test('Impedir eliminación con registros relacionados', () async {
    repository.peliculas.add(pelicula);
    repository.tieneRegistros = true;

    final resultado = await vm.eliminarPelicula('1');

    expect(resultado, isFalse);
    expect(repository.peliculas.length, 1);
    expect(vm.error, contains('registros relacionados'));
  });
}
