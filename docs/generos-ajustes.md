
# Módulos de Géneros y Ajustes - Mi Cine

## 1. Información general

- Responsable: Integrante 3.
- Rama: `feature/generos-ajustes`.
- Proyecto: Mi Cine.
- Tecnología: Flutter.
- Base de datos: Supabase (PostgreSQL).
- Arquitectura: Clean Architecture y MVVM.
- Gestión de estado: Provider y ChangeNotifier.

## 2. Funcionalidades implementadas

### Módulo de Géneros

- Consultar los géneros del usuario autenticado.
- Crear nuevos géneros.
- Editar géneros existentes.
- Eliminar géneros con confirmación.
- Validar nombres obligatorios.
- Evitar nombres duplicados.
- Consultar el catálogo de géneros.
- Selector reutilizable para el módulo de registros.
- Estados de carga, datos, vacío y error.
- Recuperación mediante reintento.
- Persistencia remota mediante Supabase.

### Módulo de Ajustes

- Visualizar el nombre y correo del usuario autenticado.
- Activar y desactivar el modo oscuro.
- Guardar la preferencia visual con SharedPreferencesAsync.
- Recuperar la preferencia al reiniciar la aplicación.
- Cerrar sesión mediante el servicio de autenticación existente.
- Confirmar el cierre de sesión.
- Gestionar estados de carga, guardado y error.

## 3. Arquitectura

Los módulos mantienen la separación de responsabilidades
mediante las capas data, domain y presentation.

### Géneros

```text
lib/features/generos/
├── data/
│   ├── models/
│   ├── repositories/
│   └── services/
├── domain/
│   ├── entities/
│   ├── exceptions/
│   └── repositories/
└── presentation/
    ├── providers/
    ├── routes/
    ├── screens/
    ├── viewmodels/
    └── widgets/
```

### Ajustes

```text
lib/features/ajustes/
├── data/
│   └── repositories/
├── domain/
│   └── repositories/
└── presentation/
    ├── providers/
    ├── routes/
    ├── screens/
    └── viewmodels/
```

### Flujo de información

Géneros:

```text
Pantalla → ViewModel → Repositorio → Servicio → Supabase
```

Ajustes:

```text
Pantalla → ViewModel → Repositorio → SharedPreferencesAsync
```

Las pantallas no realizan solicitudes directas a Supabase.
Los ViewModels utilizan los contratos de los repositorios.

## 4. Base de datos

El módulo de géneros utiliza la tabla `generos` de Supabase.

| Campo | Tipo | Descripción |
|---|---|---|
| id | UUID | Identificador del género |
| nombre | TEXT | Nombre obligatorio |
| descripcion | TEXT | Descripción opcional |
| usuario_id | UUID | Identificador del propietario |
| created_at | TIMESTAMPTZ | Fecha de creación |

Las operaciones de modificación y eliminación se filtran
por el identificador del género y del usuario autenticado.

La validación de duplicados compara los nombres sin
distinguir mayúsculas y minúsculas y elimina los espacios
sobrantes al inicio y al final.

Se debe verificar que las políticas RLS y las restricciones
de la base de datos garanticen estas reglas en el servidor.

## 5. Integración de dependencias

Responsable de la integración: Integrante 1.

Los módulos proporcionan sus propias configuraciones
de dependencias mediante:

- GenerosProviders.
- AjustesProviders.

Importar en el archivo compartido de providers:

```dart
import '../../features/generos/presentation/providers/generos_providers.dart';
import '../../features/ajustes/presentation/providers/ajustes_providers.dart';
```

Agregar dentro de la lista de providers existentes:

```dart
...GenerosProviders.providers,
...AjustesProviders.providers,
```

Los providers de géneros deben estar ubicados después
del provider de SupabaseClient.

Se deben conservar los providers de autenticación y
los correspondientes a los demás módulos.

## 6. Integración de rutas

Responsable de la integración: Integrante 1.

Los módulos proporcionan rutas independientes mediante:

- GenerosRoutes.
- AjustesRoutes.

Importar las clases desde sus respectivos archivos:

```dart
import '../../features/generos/presentation/routes/generos_routes.dart';
import '../../features/ajustes/presentation/routes/ajustes_routes.dart';
```

Ajustar las rutas relativas según la ubicación del router.

Agregar dentro de la lista de rutas existentes de GoRouter:

```dart
...GenerosRoutes.routes,
...AjustesRoutes.routes,
```

Rutas disponibles:

| Ruta | Pantalla |
|---|---|
| /generos | Gestión de géneros |
| /ajustes | Configuración de la aplicación |

Ejemplos de navegación:

```dart
context.push('/generos');
```

```dart
context.push('/ajustes');
```

Las rutas deben conservar la protección de autenticación
configurada en el router principal.

## 7. Integración del modo oscuro

Responsable de la integración: Integrante 1.

El ViewModel de ajustes proporciona el estado del tema
mediante la propiedad `themeMode`.

Importar AjustesViewModel desde:

```text
lib/features/ajustes/presentation/viewmodels/ajustes_view_model.dart
```

Dentro del método build del widget que contiene
MaterialApp.router, obtener el ViewModel:

```dart
final ajustes = context.watch<AjustesViewModel>();
```

Configurar las propiedades correspondientes:

```dart
theme: ThemeData(
  useMaterial3: true,
  colorSchemeSeed: Colors.indigo,
  brightness: Brightness.light,
),

darkTheme: ThemeData(
  useMaterial3: true,
  colorSchemeSeed: Colors.indigo,
  brightness: Brightness.dark,
),

themeMode: ajustes.themeMode,
```

Este código es un ejemplo de integración. Se deben
conservar los temas y la identidad visual definidos
por el equipo, si ya existen.

La preferencia se almacena localmente con la clave:

```text
modo_oscuro
```

SharedPreferencesAsync se utiliza únicamente para
preferencias visuales dentro del módulo de Ajustes.

No se almacenan géneros, películas, registros ni
credenciales de autenticación en estas preferencias.

## 8. Selector reutilizable de géneros

Responsable de utilizarlo: Integrante 4.

El widget GeneroSelector permite consultar el catálogo
de géneros y obtener el identificador seleccionado.

Importar:

```dart
import 'package:mi_cine_flutter/features/generos/presentation/widgets/genero_selector.dart';
```

Declarar una variable en el estado del formulario:

```dart
String? _generoId;
```

Agregar el selector dentro del formulario de registros:

```dart
GeneroSelector(
  generoId: _generoId,
  onChanged: (valor) {
    setState(() {
      _generoId = valor;
    });
  },
),
```

El selector admite los siguientes parámetros:

| Parámetro | Descripción |
|---|---|
| generoId | Identificador del género seleccionado |
| onChanged | Función que recibe el ID seleccionado |
| enabled | Permite habilitar o deshabilitar el selector |

El widget debe utilizarse dentro de un Form para
aprovechar la validación de selección obligatoria.

Ejemplo de validación:

```dart
if (!_formKey.currentState!.validate()) {
  return;
}
```

El identificador seleccionado debe utilizarse como
`genero_id` al guardar el registro de una película.

El selector incluye estados de carga, catálogo vacío,
error y reintento.

No es necesario implementar otro selector de géneros
ni realizar consultas directas a Supabase desde el
formulario de registros.

## 9. Pruebas automatizadas

Se implementaron 39 pruebas automatizadas propias.

| Grupo de pruebas | Cantidad |
|---|---:|
| GeneroModel | 3 |
| GeneroViewModel | 11 |
| GeneroSelectorViewModel | 6 |
| Widgets de géneros | 7 |
| AjustesViewModel | 12 |
| Total | 39 |

Las pruebas utilizan repositorios falsos para comprobar
el comportamiento sin depender de solicitudes remotas.

Comandos de verificación:

```bash
flutter analyze
```

```bash
flutter test --concurrency=1 --reporter expanded
```

Resultados obtenidos:

- Análisis estático: sin errores ni advertencias.
- Pruebas propias: 39 aprobadas.
- Pruebas de autenticación existentes: 8 aprobadas.
- Total de pruebas ejecutadas: 47 aprobadas.

## 10. Pruebas funcionales

Se realizaron pruebas manuales en Google Chrome
mediante una aplicación temporal conectada a Supabase.

| Prueba | Resultado |
|---|---|
| Inicio de sesión | Correcto |
| Consulta remota de géneros | Correcto |
| Estado vacío | Correcto |
| Botón para agregar género | Correcto |
| Creación de género | Correcto |
| Validación de duplicados | Correcto |
| Edición de género | Correcto |
| Persistencia remota | Correcto |
| Eliminación de género | Correcto |
| Selector reutilizable | Correcto |
| Información de cuenta | Correcto |
| Activación del modo oscuro | Correcto |
| Persistencia del tema | Correcto |
| Cierre de sesión | Correcto |

Total: 14 pruebas funcionales completadas.

## 11. Control de versiones

El desarrollo se realizó en la rama:

```text
feature/generos-ajustes
```

Los cambios fueron organizados mediante commits
incrementales y publicados en GitHub.

Repositorio:

https://github.com/DAKA-PL/Mi-Cine-Flutter

## 12. Consideraciones para la integración

- Conservar la arquitectura y estructura de carpetas.
- Utilizar los servicios de autenticación existentes.
- Integrar los providers y las rutas de ambos módulos.
- Incorporar el selector en el formulario de registros.
- No realizar solicitudes HTTP directamente desde widgets.
- No almacenar información de negocio en SharedPreferences.
- Verificar las políticas RLS y la unicidad en PostgreSQL.
- Comprobar la eliminación de géneros asociados a registros.
- Ejecutar nuevamente las pruebas después de la integración.
- Comprobar el funcionamiento en un dispositivo Android.

El archivo temporal demo_main.dart utilizado para las
pruebas independientes no forma parte de la entrega.

## 13. Estado de entrega

Los módulos de Géneros y Ajustes se encuentran
implementados y comprobados de manera independiente.

La integración definitiva con los demás módulos y
la comprobación en Android quedan pendientes de la
coordinación del equipo.
