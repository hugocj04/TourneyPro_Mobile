ib# Plan de Sprints — Flutter TourneyPro

> **Fecha de inicio:** Marzo 2026  
> **Estado actual:** Login/Logout conectados a la API. El resto de pantallas usan datos mock. No hay diferenciación por rol. La capa de servicios y modelos está vacía o incompleta.

---

## Estado de partida

| Capa | Estado |
|---|---|
| `AuthBloc` (login/logout) | ✅ Hecho y conectado a API |
| `core/services/api_service.dart` | ✅ Cliente HTTP base |
| `core/services/storage_service.dart` | ✅ Token y sesión guardados |
| `core/models/api_models.dart` | ⚠️ Solo modelo de usuario |
| Pantallas (torneos, partidos, matches) | ⚠️ Existen pero con datos mock |
| Diferenciación por rol (organizador/jugador) | ❌ No implementado |
| Servicios de negocio (`lib/services/`) | ❌ Carpeta vacía |
| BLoCs de negocio | ❌ Solo `AuthBloc` |
| Perfil / Editar perfil | ❌ No implementado |

---

## Sprint 0 — Infraestructura base y diferenciación de roles
> **Objetivo:** Antes de implementar funcionalidades, tener los cimientos listos. Sin esto el resto de sprints no se puede construir.

### Tareas comunes (organizador + jugador)

- [ ] **Modelos Dart** — crear clases con `fromJson`/`toJson` para:
  - `Torneo`, `Partido`, `Equipo`, `Jugador`
  - `Clasificacion`, `InscripcionEquipo`, `EventoPartido`, `EstadisticaJugador`
- [ ] **Servicios HTTP** — crear un servicio por recurso en `lib/services/`:
  - `TorneoService` → `GET /torneos`, `GET /torneos/{id}`, `POST`, `PUT`, `DELETE`
  - `PartidoService` → `GET /partidos`, `GET /partidos/{id}`, `GET /partidos/{id}/eventos`
  - `EquipoService` → `GET /equipos`, `GET /equipos/{id}`
  - `JugadorService` → `GET /jugadores`, `GET /jugadores/{id}`
  - `ClasificacionService` → `GET /clasificaciones`
  - `InscripcionService` → `GET /inscripciones`, `POST`, `PUT /inscripciones/{id}`
  - `EstadisticaService` → `GET /estadisticas`, `GET /estadisticas/goleadores/ranking`
  - `DashboardService` → `GET /dashboard/torneo/{id}/*`
- [ ] **Diferenciación de rol tras login** — al autenticarse, leer el campo `rol` del usuario y redirigir:
  - `rol == 'organizador'` → `DashboardOrganizadorPage`
  - `rol == 'jugador'` → `DashboardJugadorPage`
  - `rol == 'admin'` → mostrar mensaje de error ("usa la web de administración")
- [ ] **Dos dashboards con navegación distinta:**
  - Jugador: tabs `Inicio | Torneos | Partidos | Perfil`
  - Organizador: tabs `Inicio | Mis Torneos | Explorar | Perfil`

---

## Sprint 1 — Pantallas comunes conectadas a la API real
> **Objetivo:** Eliminar todos los datos mock de las pantallas que ya existen y conectarlas a endpoints reales.

### Rol: ambos (organizador y jugador)

- [ ] **Listado de torneos real** (`TournamentsListPage`)
  - Llamar a `GET /torneos`
  - Filtros por estado (`activo`, `proximo`, `finalizado`) funcionales con datos reales
  - Buscador por nombre funcional
  - BLoC: `TorneoBloc` con estados `Loading / Loaded / Error`

- [ ] **Detalle de torneo real** (`TournamentDetailPage`)
  - Info general del torneo desde `GET /torneos/{id}`
  - Tab **Clasificación** → `GET /dashboard/torneo/{id}/tabla`
  - Tab **Partidos** → `GET /partidos` filtrado por `idTorneo`
  - Tab **Goleadores** → `GET /dashboard/torneo/{id}/goleadores`

- [ ] **Listado de partidos real** (`MatchesListPage`)
  - Llamar a `GET /partidos`
  - Filtros por estado funcionales

- [ ] **Detalle de partido real** (`MatchDetailPage`)
  - Info del partido desde `GET /partidos/{id}`
  - Eventos por minuto desde `GET /partidos/{id}/eventos` (goles, tarjetas)

---

## Sprint 2 — Funcionalidades específicas del Jugador
> **Objetivo:** El jugador tiene una experiencia personalizada centrada en su equipo y sus estadísticas.

### Rol: `jugador`

- [ ] **Home personalizada**
  - Obtener el `idEquipo` del jugador logueado vía `GET /jugadores` (filtrado por `idUsuario`)
  - Mostrar **próximo partido** del equipo del jugador
  - Mostrar **último resultado** del equipo del jugador
  - Acceso rápido a "Mi equipo" y "Mis estadísticas"

- [ ] **Pantalla "Mi Equipo"** *(nueva)*
  - Nombre y logo del equipo
  - Lista de compañeros con dorsal y posición desde `GET /jugadores?idEquipo={id}`
  - Torneos en los que está inscrito el equipo → `GET /inscripciones?idEquipo={id}`

- [ ] **Pantalla "Mis Torneos"** *(nueva)*
  - Lista de torneos en los que está inscrito el equipo del jugador
  - Al pulsar uno → navega al detalle del torneo (Sprint 1)

- [ ] **Pantalla "Mis Estadísticas"** *(nueva)*
  - Lista de torneos con: partidos jugados y goles marcados por el jugador
  - Datos de `GET /estadisticas?idJugador={id}`
  - Posición en el ranking de goleadores del torneo

- [ ] **Perfil del jugador**
  - Ver: nombre, apellidos, email, teléfono, foto de perfil
  - Editar: teléfono y foto de perfil → `PUT /usuarios/{id}`
  - Mostrar equipo y dorsal actuales (solo lectura)

---

## Sprint 3 — Funcionalidades específicas del Organizador
> **Objetivo:** El organizador puede gestionar sus torneos sin necesidad de acceder al panel web de admin.

### Rol: `organizador`

- [ ] **Home del organizador**
  - Resumen de sus torneos: cuántos activos, inscripciones pendientes de revisión
  - Acceso rápido a "Crear torneo"
  - Datos de `GET /torneos?idUsuarioCreador={id}` y dashboard general

- [ ] **"Mis Torneos"** — listado filtrado
  - Solo torneos donde `idUsuarioCreador == usuario logueado`
  - Indicador de inscripciones pendientes por torneo
  - Botón flotante para crear nuevo torneo

- [ ] **Crear torneo** *(nueva pantalla con formulario)*
  - Campos: nombre, descripción, deporte, tipo de fútbol, categoría, formato (liga/copa/eliminatoria)
  - Fechas inicio y fin, ubicación, precio de inscripción, máximo de equipos
  - `POST /torneos`

- [ ] **Editar torneo** *(reutilizar formulario)*
  - Cargar datos existentes y permitir modificarlos
  - `PUT /torneos/{id}`
  - Solo habilitado si el torneo es del organizador logueado

- [ ] **Eliminar torneo**
  - Diálogo de confirmación
  - `DELETE /torneos/{id}`
  - Volver al listado tras confirmar

- [ ] **Gestión de inscripciones** *(nueva pantalla)*
  - Lista de equipos que han solicitado inscribirse: `GET /inscripciones?idTorneo={id}`
  - Para cada inscripción en estado `pendiente`: botones **Aprobar** / **Rechazar**
  - `PUT /inscripciones/{id}` con `{ estado: 'aprobada' | 'rechazada' }`

- [ ] **Generar fixture** *(acción dentro del detalle del torneo)*
  - Botón visible solo si el torneo es del organizador y aún no tiene fixture generado
  - Diálogo de confirmación → `POST /fixture/generar` con `{ idTorneo }`
  - Actualizar la lista de partidos tras generarlo

- [ ] **Dashboard del torneo propio**
  - Tabla de posiciones, goleadores, mejor ataque, mejor defensa
  - Últimos resultados y próximos partidos
  - Datos de `GET /dashboard/torneo/{id}/*`

- [ ] **Perfil del organizador**
  - Ver y editar: nombre, apellidos, teléfono, foto de perfil → `PUT /usuarios/{id}`

---

## Sprint 4 — Pulido, manejo de errores y UX
> **Objetivo:** La app es funcional desde el Sprint 3. Este sprint la hace robusta y presentable.

### Tareas comunes (organizador + jugador)

- [ ] **Manejo de errores global**
  - Mensajes de error claros cuando la API falla o no hay conexión
  - Estados vacíos con ilustración cuando no hay datos (ya existe `EmptyState` widget)
  - Timeout e interceptor de token expirado → redirigir al login

- [ ] **Pull to refresh** en todas las listas (torneos, partidos, inscripciones)

- [ ] **Indicadores de carga** consistentes en toda la app (skeletons o spinners)

- [ ] **Splash screen con rol** — al arrancar la app con sesión guardada, redirigir al dashboard correcto según el rol almacenado

- [ ] **Foto de perfil** — subida de imagen desde galería o cámara

- [ ] **Validaciones en formularios** — crear/editar torneo con validaciones de campo obligatorio, formato de fecha, precio numérico, etc.

- [ ] **Registro de nuevo usuario** — pantalla de registro con rol seleccionable (organizador o jugador), actualmente comentada en el router

---

## Resumen de nuevas pantallas por sprint

| Pantalla | Sprint | Rol |
|---|---|---|
| `DashboardOrganizadorPage` | S0 | Organizador |
| `DashboardJugadorPage` | S0 | Jugador |
| `TournamentsListPage` (real) | S1 | Ambos |
| `TournamentDetailPage` (real) | S1 | Ambos |
| `MatchesListPage` (real) | S1 | Ambos |
| `MatchDetailPage` (real) | S1 | Ambos |
| `MiEquipoPage` | S2 | Jugador |
| `MisTorneosJugadorPage` | S2 | Jugador |
| `MisEstadisticasPage` | S2 | Jugador |
| `PerfilJugadorPage` | S2 | Jugador |
| `MisTorneosOrganizadorPage` | S3 | Organizador |
| `TorneoFormPage` (crear/editar) | S3 | Organizador |
| `GestionInscripcionesPage` | S3 | Organizador |
| `PerfilOrganizadorPage` | S3 | Organizador |
| `RegisterPage` | S4 | Ambos |

## Nuevos BLoCs necesarios

| BLoC | Usado en |
|---|---|
| `TorneoBloc` | Listado y detalle de torneos |
| `PartidoBloc` | Listado y detalle de partidos |
| `JugadorBloc` | Mi equipo, mis estadísticas |
| `InscripcionBloc` | Gestión de inscripciones (organizador) |
| `DashboardBloc` | Home y dashboard de torneo |
| `PerfilBloc` | Editar perfil |
