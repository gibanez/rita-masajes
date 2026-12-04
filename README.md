# Rita Masajes & Bienestar

Landing page de una sola pantalla para los servicios de masajes de Rita, montada sobre el backend PHP + Slim 4 + DDD liviano de la base.

- Sitio público: `GET /` (landing con secciones de inicio, servicios, gabinete y contacto).
- Reservas: botones y enlaces directos a WhatsApp (`3815 79-1769`).
- API disponible para salud, login y consultas.

## Stack

- PHP 7.4 como objetivo (`config.platform` en `composer.json`), probado localmente en PHP 8.5.
- Slim 4 + PHP-DI 6 + SQLite + Phinx.
- Frontend estático: HTML + CSS, sin build. La landing vive en `src/Apps/Site/Infrastructure/Views/home.html` y sus estilos en `public/assets/landing.css`.

## Cómo correr

```powershell
composer install
Copy-Item .env.example .env
# Generar un JWT_SECRET de 64 hex y ajustar DB_PATH si hace falta.
vendor/bin/phinx migrate
php -S localhost:9000 -t public
```

Luego abrir `http://localhost:9000/`.

También se puede usar `composer test` o `vendor/bin/pest` para correr los tests.

## Rutas

| Método | Ruta | Auth | Descripción |
| --- | --- | --- | --- |
| `GET` | `/` | público | Landing de Rita |
| `GET` | `/api/ping` | público | Health check |
| `POST` | `/api/auth/login` | público | Login de administración |
| `POST` | `/api/inquiries` | público | Guarda una consulta |
| `GET` | `/api/inquiries` | JWT | Lista las consultas recibidas |

## Estructura

```
public/                      # document root
  assets/landing.css         # estilos de la landing
  index.php                  # entry point de Slim
src/
  Apps/
    Api/                     # Auth, Admin e Inquiry
    Site/                    # controller, ruta y vista de la landing
  Shared/                    # Env, JSON, SQLite y DI
database/migrations/         # admins e inquiries
storage/                     # base SQLite (no se versiona)
```

## Migraciones

- `admins`: administradores para el login por JWT.
- `inquiries`: consultas enviadas por la API.

```powershell
vendor/bin/phinx migrate
vendor/bin/phinx status
```

## Deploy

1. `composer install --no-dev --optimize-autoloader`.
2. Apuntar el document root a `public/` o usar el `.htaccess` raíz descripto en `AGENTS.md`.
3. Crear `.env` con `JWT_SECRET` propio y `APP_DEBUG=false`.
4. Subir `storage/database.sqlite` ya migrado o correr `phinx migrate` en el servidor.

## Documentación

- `AGENTS.md`: convenciones genéricas del stack.
- `proyect.md`: decisiones y estado de este proyecto.
