# AGENTS.md — Mesa de Ayuda

## Repos

| Role | Path | Tech |
|------|------|------|
| **Frontend** | `C:\Users\Cristobal\Desktop\fronend` | Flutter 3.x, Dart ^3.12 |
| **Backend** | `C:\Users\Cristobal\Desktop\backend` | NestJS 11, TypeORM 1.x, PostgreSQL |

---

## Commands

### Frontend
```sh
flutter pub get
flutter analyze                 # 0 errors required
flutter test                    # smoke test
flutter build apk --debug
```

### Backend
```sh
npm run start:dev               # dev server http://localhost:3000 (--watch)
npm run build                   # nest build (compile check)
npm run lint                    # eslint fix — flat config (eslint.config.mjs)
npm run test                    # jest unit tests
npm run test:e2e                # e2e tests
```

---

## Build Quirks

- **Android**: `android/app/build.gradle.kts` requires `isCoreLibraryDesugaringEnabled = true`, `multiDexEnabled = true`, and `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")` — needed by `flutter_local_notifications`.
- **No codegen**: `build_runner` and `json_serializable` are in pubspec but unused. All models use manual `factory fromJson()`. Do NOT run `build_runner`.
- **API baseUrl**: hardcoded in `lib/core/config/api_config.dart`. Change to device-accessible IP (currently `192.168.1.37:3000`).
- **Theme**: default = `AppThemeMode.light` (not system). All grey colors via `AppColors.textSecondary(context)`, `textTertiary(context)`, `iconInactive(context)`.
- **Backend `.env`** (actual): `DB_PASSWORD=12345`, `DB_SYNC=true`, `JWT_SECRET=mi_secreto_jwt`, `JWT_EXPIRES_IN=604800`.
- **No migrations**: `synchronize: true` is the ONLY schema strategy. Entities registered manually in `src/config/database.config.ts`.
- **Seed**: `SeedService` auto-runs on startup (`OnApplicationBootstrap`). Checks if `roles` table is empty. Admin user: `admin@mesaayuda.com` / `Admin123456`.

---

## Full Project Structure

### Backend (`backend/src/`) — 48 archivos .ts

```
src/
  app.module.ts
  main.ts
  auth/
    auth.controller.ts
    auth.module.ts
    auth.service.ts
    jwt.strategy.ts
    dto/
      dispositivo.dto.ts
      login.dto.ts
    guards/
      jwt-auth.guard.ts
      roles.guard.ts
  categorias/
    categorias.controller.ts
    categorias.module.ts
    categorias.service.ts
    entities/
      categoria.entity.ts
      tipo-problema.entity.ts
  common/
    decorators/
      current-user.decorator.ts
      roles.decorator.ts
    filters/
      http-exception.filter.ts
    types/
      index.ts
  config/
    database.config.ts
    firebase.config.ts
    jwt.config.ts
  entities/
    device-token.entity.ts
    estado-ticket.entity.ts
    prioridad.entity.ts
    rol.entity.ts
  historial/
    entities/
      historial-ticket.entity.ts
  notificaciones/
    fcm.service.ts
    notificaciones.controller.ts
    notificaciones.gateway.ts
    notificaciones.module.ts
    notificaciones.service.ts
    entities/
      notificacion.entity.ts
  seed/
    seed.module.ts
    seed.service.ts
  tickets/
    tickets.controller.ts
    tickets.module.ts
    tickets.service.ts
    dto/
      cambiar-estado.dto.ts
      crear-ticket.dto.ts
    entities/
      ticket.entity.ts
  usuarios/
    usuarios.controller.ts
    usuarios.module.ts
    usuarios.service.ts
    dto/
      crear-usuario.dto.ts
      editar-usuario.dto.ts
    entities/
      especialidad.entity.ts
      usuario.entity.ts
```

### Frontend (`fronend/lib/`) — 61 archivos .dart

```
lib/
  app.dart
  main.dart
  core/
    config/
      api_config.dart
    constants/
      app_constants.dart
    network/
      api_client.dart
      auth_interceptor.dart
    router/
      app_router.dart
    services/
      biometric_service.dart
      fcm_service.dart
      local_notifications_service.dart
      socket_service.dart
    theme/
      app_colors.dart
      app_text_styles.dart
      app_theme.dart
      theme_provider.dart
    utils/
      screen_size.dart
  data/
    datasources/
      remote/
        auth_remote_datasource.dart
        ticket_remote_datasource.dart
        user_remote_datasource.dart
    models/
      categoria_model.dart
      notificacion_model.dart
      ticket_model.dart
      tipo_problema_model.dart
      user_model.dart
    repositories/
      auth_repository.dart
      ticket_repository.dart
      user_repository.dart
  features/
    admin/
      screens/
        create_user_screen.dart
        edit_user_screen.dart
        manage_users_screen.dart
        reportes_screen.dart
      services/
        reporte_pdf_service.dart
      widgets/
        user_card.dart
        user_form.dart
    auth/
      screens/
        login_screen.dart
      widgets/
        enable_biometric_dialog.dart
    home/
      screens/
        admin_home_screen.dart
        tecnico_home_screen.dart
        user_home_screen.dart
      widgets/
        category_button.dart
        ticket_card.dart
    notifications/
      screens/
        notifications_screen.dart
      widgets/
        notification_tile.dart
    settings/
      screens/
        settings_screen.dart
    shared/
      widgets/
        custom_app_bar.dart
        empty_state.dart
        loading_overlay.dart
    ticket/
      screens/
        create_ticket_screen.dart
        my_tickets_screen.dart
        ticket_detail_screen.dart
      widgets/
        estado_badge.dart
        problema_selector.dart
        ubicacion_tile.dart
        urgente_badge.dart
  providers/
    auth_provider.dart
    categoria_provider.dart
    notification_provider.dart
    ticket_provider.dart
    user_provider.dart
```

### Providers clave

| Provider | Tipo | Descripción |
|----------|------|-------------|
| `authProvider` | StateNotifier<AuthState> | Status, user, token + `biometricEnabledProvider` (FutureProvider) |
| `ticketListProvider` | StateNotifier<TicketListState> | tickets, loading, error |
| `userListProvider` | StateNotifier<UserListState> | admin user management |
| `categoriasProvider` | FutureProvider<List<CategoriaModel>> | GET /categorias |
| `themeModeProvider` | StateNotifier<AppThemeMode> | light/dark/system, persisted |

### Routes (`lib/core/router/app_router.dart`)

| Ruta | Pantalla |
|------|----------|
| `/login` | Login |
| `/usuario` | Home usuario |
| `/usuario/crear-ticket/:categoriaId` | Crear ticket |
| `/usuario/mis-tickets` | Tickets del usuario |
| `/tecnico` | Home técnico |
| `/admin` | Home admin |
| `/admin/usuarios` | Gestionar usuarios |
| `/admin/usuarios/crear` | Crear usuario |
| `/admin/usuarios/editar/:userId` | Editar usuario |
| `/admin/reportes` | Reportes PDF |
| `/ticket/:id` | Detalle ticket |
| `/notificaciones` | Notificaciones |
| `/ajustes` | Ajustes |

**Auth redirect**: rolId 1→`/admin`, 2→`/tecnico`, 3→`/usuario`.

### Convenciones Frontend

- Screens = pure widgets; lógica en providers.
- Todos los strings en español.
- Responsive via `ScreenSize` (porcentajes): `width(context)*0.05`.
- `AppTextStyles.{titleBold, subtitleSemiBold, bodyRegular, caption}(context, color: ...)`.
- Biometric: `BiometricService` (local_auth). Login→offer→store `biometricKey`→próximo launch fingerprint.
- Empty states: cada pantalla de lista tiene ilustración + mensaje.
- `fromJson()` en modelos: intenta camelCase (TypeORM serialization) → fallback snake_case.

---

## Database — PostgreSQL (`mesa_ayuda`, 11 tablas)

`DB_SYNC=true` — TypeORM auto-crea tablas al iniciar.

### `roles`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | int | PK | | auto, 1=admin 2=tecnico 3=usuario |
| nombre | varchar(50) | | | |
| *Rel:* `1──* usuarios` | | | | |

### `especialidades`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | int | PK | | auto, 1=Sistemas 2=Mantenimiento 3=Internet |
| nombre | varchar(100) | | | |
| *Rel:* `1──* usuarios` | | | | |

### `usuarios`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | uuid | PK | | generado |
| nombres | varchar(255) | | | |
| email | varchar(255) | | | unique |
| password_hash | varchar(255) | | | bcrypt |
| cargo | varchar(255) | | | |
| piso | varchar(50) | | | |
| oficina | varchar(50) | | | |
| rol_id | int | | FK→roles.id | |
| especialidad_id | int | | FK→especialidades.id | nullable (solo técnicos) |
| activo | boolean | | | default true |
| created_at | timestamp | | | default NOW() |
| updated_at | timestamp | | | default NOW() |
| *Rel:* `1──* tickets` (usuario/tecnico), `1──* device_tokens`, `1──* notificaciones`, `1──* historial_tickets` | | | | |

### `estados_ticket`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | int | PK | | auto, 1=Pendiente 2=En Progreso 3=Resuelto |
| nombre | varchar(50) | | | |
| orden | int | | | |
| *Rel:* `1──* tickets`, `1──* historial_tickets` | | | | |

### `prioridades`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | int | PK | | auto, 1=Normal 2=Urgente |
| nombre | varchar(50) | | | |
| nivel | int | | | 0=Normal, 1=Urgente |
| *Rel:* `1──* tickets` | | | | |

### `categorias`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | int | PK | | auto, 1=Sistemas 2=Mantenimiento PCs 3=Internet |
| nombre | varchar(100) | | | |
| icono | varchar(50) | | | |
| orden | int | | | |
| *Rel:* `1──* tipos_problema`, `1──* tickets` | | | | |

### `tipos_problema`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | int | PK | | auto |
| categoria_id | int | | FK→categorias.id | |
| nombre_interno | varchar(100) | | | slug |
| nombre_mostrar | varchar(255) | | | display |
| *Rel:* `1──* tickets` | | | | |

### `tickets`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | uuid | PK | | generado |
| usuario_id | uuid | | FK→usuarios.id | quien reporta |
| tecnico_id | uuid | | FK→usuarios.id | nullable, asignado |
| categoria_id | int | | FK→categorias.id | |
| tipo_problema_id | int | | FK→tipos_problema.id | |
| prioridad_id | int | | FK→prioridades.id | |
| estado_id | int | | FK→estados_ticket.id | default 1 (Pendiente) |
| descripcion | text | | | |
| created_at | timestamp | | | default NOW() |
| updated_at | timestamp | | | default NOW() |
| *Rel:* `1──* historial_tickets`, `1──* notificaciones` | | | | |

### `historial_tickets`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | int | PK | | auto |
| ticket_id | uuid | | FK→tickets.id | |
| usuario_id | uuid | | FK→usuarios.id | quien hizo el cambio |
| estado_anterior_id | int | | FK→estados_ticket.id | nullable |
| estado_nuevo_id | int | | FK→estados_ticket.id | |
| comentario | text | | | nullable |
| created_at | timestamp | | | default NOW() |

### `notificaciones`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | int | PK | | auto |
| usuario_id | uuid | | FK→usuarios.id | |
| ticket_id | uuid | | FK→tickets.id | nullable |
| tipo | varchar(50) | | | |
| titulo | varchar(255) | | | |
| cuerpo | text | | | |
| leida | boolean | | | default false |
| created_at | timestamp | | | default NOW() |

### `device_tokens`
| Columna | Tipo | PK | FK | Notas |
|---------|------|----|----|-------|
| id | int | PK | | auto |
| usuario_id | uuid | | FK→usuarios.id | |
| token | text | | | FCM token |
| plataforma | varchar(50) | | | android/ios |
| activo | boolean | | | default true |
| created_at | timestamp | | | default NOW() |

### Relaciones clave
```
roles 1──* usuarios
especialidades 1──* usuarios
usuarios 1──* tickets (reportante)
usuarios 1──* tickets (técnico, nullable)
usuarios 1──* device_tokens
usuarios 1──* notificaciones
usuarios 1──* historial_tickets
categorias 1──* tipos_problema
categorias 1──* tickets
tipos_problema 1──* tickets
prioridades 1──* tickets
estados_ticket 1──* tickets
estados_ticket 1──* historial_tickets
tickets 1──* historial_tickets
tickets 1──* notificaciones
```

---

## Key Endpoints & Contracts

| Method | Path | Auth | Role |
|--------|------|------|------|
| POST | `/auth/login` | No | — |
| GET | `/auth/perfil` | JWT | any |
| GET | `/categorias` | No | — |
| GET/POST | `/usuarios` | JWT | admin |
| PUT/DELETE | `/usuarios/:id` | JWT | admin |
| POST | `/tickets` | JWT | usuario |
| GET | `/tickets` | JWT | all (filtrado por rol) |
| GET | `/tickets/urgentes` | JWT | all |
| GET | `/tickets/:id` | JWT | any |
| PUT | `/tickets/:id/estado` | JWT | admin, tecnico |
| PUT | `/tickets/:id/asignar` | JWT | admin |
| GET | `/notificaciones` | JWT | any |
| PUT | `/notificaciones/:id/leer` | JWT | any |

### Auth
`POST /auth/login {email, password}` → `{token, usuario: {id, nombres, email, cargo, piso, oficina, rol_id, rol, especialidad_id}}`

### JWT Payload
```ts
interface UserPayload {
  id: string;
  email: string;
  rol: string;           // 'admin' | 'tecnico' | 'usuario'
  rol_id: number;
  especialidad_id: number | null;
  nombres: string;
  piso: string;
  oficina: string;
  cargo: string;
}
```

### RolesGuard
Compara `user.rol` (string del JWT) con `@Roles('admin')` etc.

### Ticket transitions
`1→2`, `2→3`, `2→1`. Cada transición crea `historial_tickets` + notificación.

### Socket.IO Gateway (`notificaciones.gateway.ts`)
- Handshake: `rol` + `especialidad_id` en query
- Admin → room `admins`
- Técnico → rooms `tecnicos:{especialidadId}` + `tecnicos`
- Eventos: `nuevo_ticket`, `actualizar_ticket`

---

## Seed Data (Auto-seed en startup)

**Roles**: admin(1), tecnico(2), usuario(3)
**Estados**: Pendiente(1), En Progreso(2), Resuelto(3)
**Prioridades**: Normal(nivel 0), Urgente(nivel 1)
**Especialidades**: Sistemas(1), Mantenimiento de Computadoras(2), Internet(3)
**Categorías**: Sistemas(1), Mantenimiento de PCs(2), Internet(3)
**Tipos de problema**: 25 total (8 Sistemas, 10 Mantenimiento, 7 Internet)
**Admin**: `admin@mesaayuda.com` / `Admin123456`

---

## Architecture & Logic

### Técnico routing (categoría → especialidad)

Cuando se crea un ticket, se notifica a técnicos según la categoría del ticket, no según la especialidad del usuario que reporta:

```
categoria_id 1 (Sistemas)           → especialidad_id 1 (Sistemas)
categoria_id 2 (Mantenimiento PCs)  → especialidad_id 2 (Mantenimiento)
categoria_id 3 (Internet)           → especialidad_id 3 (Internet)
```

Aplica en:
- `tickets.service.ts:69-74` — mapping `categoriaToEspecialidad`
- `tickets.service.ts:79-81` — filtro de técnicos en DB
- `tickets.service.ts:111-117` — Socket.IO emit por especialidad

### Técnico ticket list

El técnico ve en `GET /tickets`:
1. Tickets asignados a él (`tecnicoId = su id`)
2. Tickets sin asignar (`tecnicoId IS NULL`) de su especialidad (`categoriaId = su especialidad_id`)

Código en `tickets.service.ts:135-143`:

```ts
if (usuario.rol === 'tecnico') {
  if (usuario.especialidad_id) {
    query.where(
      '(ticket.tecnicoId = :id OR (ticket.tecnicoId IS NULL AND ticket.categoriaId = :categoriaId))',
      { id: usuario.id, categoriaId: usuario.especialidad_id },
    );
  } else {
    query.where('ticket.tecnicoId = :id', { id: usuario.id });
  }
}
```

### Status change
- `PUT /tickets/:id/estado` recibe `{estado_id, comentario?}` (comentario opcional)
- Frontend: `ticket_remote_datasource.dart:50-56` — no envía `comentario` si es null
- Transiciones válidas: Pendiente(1)→En Progreso(2), En Progreso(2)→Pendiente(1), En Progreso(2)→Resuelto(3)

---

## Cambios realizados — Sesión 1 (10 Jun 2026)

### 1. Backend — Técnico routing por categoría
**Archivo**: `tickets.service.ts:69-81, 111-117`
- Antes: usaba `usuario.especialidadId` para filtrar técnicos (null para usuarios normales → nadie recibía notificación)
- Ahora: mapea `categoria_id` del ticket → `especialidad_id` (1→1, 2→2, 3→3)

### 2. Backend — Técnico ve tickets sin asignar
**Archivo**: `tickets.service.ts:135-143, 175-185`
- Antes: técnico solo veía `ticket.tecnicoId = su id` (vacío hasta que admin asigne)
- Ahora: técnico ve asignados + no asignados de su especialidad

### 3. Frontend — No enviar comentario null
**Archivo**: `ticket_remote_datasource.dart:50-56`
- Antes: enviaba `"comentario": null` en el body → posible error DTO
- Ahora: construye map condicional, omite `comentario` si es null

### 4. Frontend — SnackBar error color
**Archivo**: `ticket_detail_screen.dart:156`
- Antes: `Colors.red`
- Ahora: `AppColors.urgenteLight`

### 5. Frontend — Empty state texto técnico
**Archivo**: `tecnico_home_screen.dart:95`
- Antes: `"Los tickets asignados aparecerán aquí"`
- Ahora: `"No hay tickets pendientes para tu especialidad"`

---

## Firebase (optional)

FCM + `flutter_local_notifications` configurados pero requieren `google-services.json` / `GoogleService-Info.plist`. Backend `initializeFirebase()` es no-op sin credenciales. Sin Firebase, Socket.IO funciona para notificaciones in-app.

---

## Próximos pasos / Pendientes

- [ ] Rebuild backend + reiniciar: `npm run start:dev`
- [ ] Rebuild APK: `flutter build apk --debug`
- [ ] Probar flujo completo:
  - Usuario crea ticket → ¿admin + técnico correcto reciben notif?
  - Técnico lista tickets → ¿ve tickets sin asignar de su especialidad?
  - Cambiar estado → ¿funciona sin error?
  - Detalle ticket → ¿muestra tipo_problema, datos usuario (nombres, cargo, piso, oficina)?
- [ ] Probar PDF reportes desde admin
- [ ] Probar biometric toggle on/off persiste
