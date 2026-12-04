# Mi Cine — Módulo de autenticación

## 1. Responsabilidades

**Integrante:** 1  
**Rama de desarrollo:** `feature/auth`  
**Proyecto:** Mi Cine

Responsable de la configuración inicial del proyecto, arquitectura base, integración con Supabase, autenticación, navegación protegida e inyección de dependencias.

## 2. Tecnologías utilizadas

- Flutter y Dart.
- Supabase Authentication.
- PostgreSQL.
- Provider.
- ChangeNotifier.
- go_router.
- Flutter Secure Storage.
- Flutter Test.

## 3. Arquitectura

El proyecto utiliza Clean Architecture y el patrón MVVM, separando las responsabilidades en tres capas:

- **Domain:** entidades y contratos de repositorios.
- **Data:** implementación de los repositorios y comunicación con Supabase.
- **Presentation:** pantallas, formularios y ViewModel.

### Estructura del módulo

```text
lib/
├── core/
│   ├── config/
│   ├── constants/
│   ├── errors/
│   ├── providers/
│   ├── router/
│   ├── services/
│   ├── theme/
│   └── widgets/
└── features/
    └── auth/
        ├── data/
        ├── domain/
        └── presentation/
```

## 4. Funcionalidades implementadas

- Registro de usuarios.
- Inicio de sesión mediante correo y contraseña.
- Confirmación de correo electrónico.
- Validación de formularios.
- Visualización y ocultación de contraseñas.
- Persistencia segura de la sesión.
- Recuperación de sesión al abrir la aplicación.
- Cierre de sesión.
- Protección de rutas.
- Indicadores de carga.
- Manejo de errores de autenticación y conexión.

## 5. Base de datos

Se utiliza Supabase con PostgreSQL como base de datos remota.

| Tabla | Descripción |
|---|---|
| `peliculas` | Catálogo de películas. |
| `generos` | Catálogo de géneros cinematográficos. |
| `registros_peliculas` | Registros personales de películas vistas o pendientes. |

La autenticación utiliza la tabla `auth.users`, administrada por Supabase.

### Tabla registros_peliculas

| Campo | Tipo |
|---|---|
| id | UUID |
| usuario_id | UUID |
| pelicula_id | UUID |
| genero_id | UUID |
| estado | TEXT |
| calificacion | INTEGER |
| fecha_registro | TIMESTAMPTZ |

Los estados permitidos son `vista` y `pendiente`.

La calificación de una película vista debe estar entre 1 y 5. Las películas pendientes no tienen calificación.

## 6. Seguridad

Se implementaron políticas Row Level Security (RLS) en las tres tablas.

- Los usuarios autenticados pueden consultar los catálogos de películas y géneros.
- Los usuarios pueden modificar o eliminar los elementos del catálogo que les pertenecen.
- Los registros personales únicamente pueden ser consultados, creados, modificados o eliminados por su propietario.
- Las sesiones de autenticación se almacenan mediante Flutter Secure Storage.
- No se utilizan claves privadas de administración en la aplicación.

## 7. Navegación

La navegación se administra mediante go_router.

| Ruta | Descripción | Acceso |
|---|---|---|
| `/login` | Inicio de sesión | Público |
| `/register` | Registro de usuario | Público |
| `/` | Pantalla principal provisional | Protegido |

Los usuarios sin una sesión activa son redirigidos al inicio de sesión.

La confirmación de correo electrónico utiliza el enlace profundo:

`micine://auth-callback`

## 8. Inyección de dependencias

Provider permite proporcionar las dependencias necesarias para el funcionamiento de la autenticación.

- SupabaseClient.
- AuthRepository.
- AuthViewModel.

Las pantallas no realizan solicitudes directas a Supabase. La comunicación se realiza mediante el repositorio.

## 9. Pruebas manuales

| Prueba | Resultado |
|---|---|
| Visualización de inicio de sesión | Superada |
| Registro de usuario | Superada |
| Confirmación de correo | Superada |
| Inicio de sesión correcto | Superada |
| Persistencia de sesión | Superada |
| Cierre de sesión | Superada |
| Credenciales incorrectas | Superada |
| Manejo de errores de conexión | Superada |

Las pruebas se realizaron utilizando un dispositivo Android físico.

## 10. Pruebas automatizadas

Se implementaron ocho pruebas automatizadas.

### Pruebas de widgets

- Visualización de la pantalla de inicio de sesión.
- Validación de campos vacíos.
- Navegación hacia la pantalla de registro.

### Pruebas unitarias del AuthViewModel

- Estado inicial sin autenticación.
- Inicio de sesión correcto.
- Inicio de sesión incorrecto.
- Registro que requiere confirmación de correo.
- Cierre de sesión correcto.

### Resultados

- `flutter analyze`: sin problemas detectados.
- `flutter test`: ocho pruebas superadas.

Las pruebas automatizadas utilizan un repositorio simulado y no requieren conexión con Supabase.

## 11. Pruebas de seguridad RLS

Se realizaron pruebas mediante SQL, simulando usuarios autenticados.

| Operación | Resultado |
|---|---|
| Consultar registros propios | Permitido |
| Consultar registros ajenos | Bloqueado |
| Modificar registros ajenos | Bloqueado |
| Eliminar registros ajenos | Bloqueado |
| Crear registros a nombre de otro usuario | Bloqueado |

Los datos temporales utilizados durante las pruebas fueron revertidos mediante ROLLBACK.

## 12. Ejecución del proyecto

Ejecutar los siguientes comandos desde la raíz del proyecto:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## 13. Integración con el equipo

La configuración base, la conexión con Supabase y la autenticación quedan disponibles para la integración de los siguientes módulos:

- Películas.
- Géneros.
- Ajustes.
- Registros de películas.

La pantalla principal de autenticación es provisional y deberá integrarse con la navegación definitiva del equipo.

## 14. Conclusión

Se implementó un sistema de autenticación remota con persistencia segura de sesión, navegación protegida, manejo de errores y pruebas automatizadas.

La arquitectura base permite que los demás integrantes desarrollen sus módulos de manera organizada e independiente.