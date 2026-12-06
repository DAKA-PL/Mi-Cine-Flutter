class AppConstants {
  AppConstants._();

  static const String appName = 'Mi Cine';

  // Tablas de Supabase
  static const String peliculasTable = 'peliculas';
  static const String generosTable = 'generos';
  static const String registrosTable = 'registros_peliculas';

  // Estados de seguimiento
  static const String estadoVista = 'vista';
  static const String estadoPendiente = 'pendiente';

  // Calificaciones
  static const int minCalificacion = 1;
  static const int maxCalificacion = 5;
}