# Proyecto — documentación específica

> **Qué es este archivo.** Documenta **este proyecto en particular**: qué módulos tiene, qué decisiones propias tomó y cómo se despliega. Se completa/edita en cada fork.
> `AGENTS.md` contiene las convenciones **genéricas** del stack (iguales en todos los proyectos): no hace falta tocarlo acá.
> OpenCode carga este archivo automáticamente porque está listado en `opencode.jsonc` (`instructions`).
> Si una decisión de este proyecto contradice a `AGENTS.md`, gana este archivo (se carga después).

## Identidad

- **Nombre:** Rita Masajes & Bienestar
- **Descripción:** landing page para los servicios de masajes de Rita, con reservas por WhatsApp, sobre un backend PHP 7.4 + Slim 4 + DDD liviano.
- **Estado:** landing lista para publicar y API base disponible.
- **Repositorio:** https://github.com/gibanez/rita-masajes

## Stack

- **PHP:** objetivo 7.4 (`config.platform` en `composer.json`); probado localmente en PHP 8.5.
- **Base de datos:** SQLite (`storage/database.sqlite`), migrada con Phinx.
- **Frontend:** HTML + CSS sin build. La landing se sirve desde el módulo `Site`; no hay SPA ni CMS.
- **Hosting / deploy:** `php -S localhost:9000 -t public` para desarrollo; Apache con `public/.htaccess` para producción.

## Módulos

| Módulo | Ruta base | Entidad principal | Estado |
| --- | --- | --- | --- |
| `Auth` | `POST /api/auth/login` | – | listo (JWT HS256) |
| `Admin` | – | `Admin` | listo (repositorio + seed) |
| `Inquiry` | `POST /api/inquiries` y `GET /api/inquiries` (protegido) | `Inquiry` | listo |

Rutas de salud: `GET /api/ping`.

El módulo `Page` y su CMS fueron removidos de este fork: la landing es estática y no administra contenido desde la base.

## Autenticación

- `POST /api/auth/login` recibe `{ email, password }` y devuelve `{ token, admin }`.
- Token JWT HS256 firmado con `JWT_SECRET`, con `sub` = id del admin y vencimiento `JWT_TTL`.
- `JwtAuthMiddleware` protege el listado de `Inquiry`.
- Usuario semilla de desarrollo: `admin@example.com` / `admin1234`.

## Frontend

- **Landing** (`src/Apps/Site/Infrastructure/Views/home.html`): una sola página con navegación por anclas (`#inicio`, `#servicios`, `#gabinete`, `#contacto`).
- **Estilos** (`public/assets/landing.css`): paleta azul/celeste/rosa, layout responsive y tarjetas de servicios.
- **Conversión:** todos los llamados a la acción abren WhatsApp con mensajes precargados al `5493815791769`.
- **Sin dependencias externas:** el logo y los íconos son SVG inline; no hay imágenes ni fuentes remotas.
- No hay panel de administración. La API de `Inquiry` queda disponible para una futura integración del formulario de contacto.

## Base de datos y migraciones propias

- `admins`: `id` (UUID), `name`, `email` único, `password_hash`, `status`.
- `inquiries`: `id` (UUID), `name`, `email`, `message`, `created_at`.
- Semilla: un admin de desarrollo.
- Comandos: `vendor/bin/phinx migrate`, `vendor/bin/phinx rollback`, `vendor/bin/phinx status`.

## Decisiones y patrones propios

- La landing se renderiza con `SiteController` y `home.html` para conservar el mismo entry point de Slim que la API.
- El CSS de la landing se copió del diseño entregado y se referencia con ruta absoluta (`/assets/landing.css`), para que funcione tanto en `/` como en cualquier deploy con document root en `public/`.
- El sitio es de una sola página: no hay rutas `/about` ni `/contact`; el contacto se resuelve por WhatsApp.
- `ext-sodium` se declara en `config.platform` de Composer porque el PHP local no la trae; HS256 no la usa.

## Deploy

1. `composer install --no-dev --optimize-autoloader` (con `--ignore-platform-req=ext-sodium` si hiciera falta).
2. Apuntar el document root a `public/` (o usar el `.htaccess` raíz descripto en `AGENTS.md`).
3. Generar `.env` con `JWT_SECRET` propio y `APP_DEBUG=false`.
4. Subir `storage/database.sqlite` ya migrado (o correr `phinx migrate` en el server).

## Gotchas

- `lcobucci/jwt 4.3`: `ValidAt` recibe un `Lcobucci\Clock\Clock`, no un `DateTimeImmutable`; usar `new ValidAt(SystemClock::fromUTC())`.
- En el PHP local de esta máquina falta `ext-zip`: Composer cae a clonar cada paquete (lento). Correr `php -d extension=zip C:\composer\composer.phar install` o habilitar `extension=zip` en el `php.ini`.
- `php -S` no lee `.htaccess`: las rutas caen al `index.php` por el fallback del servidor embebido.
- `APP_DEBUG=true` muestra el detalle de las excepciones: apagarlo en producción.
- Si se cambia el usuario semilla, actualizar también la documentación.

## Pendientes

- [ ] Definir si el formulario de contacto se integra a `POST /api/inquiries` o si el canal principal sigue siendo WhatsApp.
- [ ] Agregar tests de integración HTTP para la landing y la API.
- [ ] Reemplazar el front vanilla por Astro/Vue si el proyecto lo requiere.
