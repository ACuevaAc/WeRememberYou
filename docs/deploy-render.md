# Despliegue de la API en Render

Esta guía despliega `wry_backend` (Laravel) en **Render Free** usando Docker y una base de datos **MySQL compatible gratuita en TiDB Cloud Starter**. El frontend Flutter se ejecuta en local o en el dispositivo y apunta a la URL pública de Render con `--dart-define`.

```text
Flutter (local / móvil)  ──HTTPS──>  Render (Docker: Nginx + PHP-FPM)  ──TLS──>  TiDB Cloud (MySQL)
```

## Requisitos

- Cuenta de Render creada con GitHub.
- Cuenta de TiDB Cloud (plan Starter, sin tarjeta).
- La rama con el código en GitHub (`feature/ui-group-paciente`).
- El `Dockerfile` y `render.yaml` de este repositorio ya subidos.

## 1. Crear la base de datos en TiDB Cloud

1. En TiDB Cloud: **Create Resource → Starter → MySQL Compatible**. Elige la región más cercana a la de Render (`eu-central-1` si usas Fráncfort).
2. En el cluster: **Connect → Public → General**. Anota:
   - Host (por ejemplo `gateway01.eu-central-1.prod.aws.tidbcloud.com`)
   - Puerto `4000`
   - Usuario (tiene la forma `xxxxxxxx.root`)
3. Pulsa **Generate Password** y guarda la contraseña.
4. En **SQL Editor** crea la base de datos de la aplicación:

   ```sql
   CREATE DATABASE IF NOT EXISTS werememberyou;
   ```

   No uses `sys`: es una base interna de TiDB. Si por permisos no puedes crear `werememberyou`, `test` sirve como alternativa, pero lo recomendable es la base propia.
5. En **IP Access List** añade `0.0.0.0/0`. Los servicios Free de Render no tienen IP de salida fija; sin esta regla la conexión se rechaza. El tráfico va cifrado con TLS y protegido por contraseña.

## 2. Crear el servicio en Render

En Render: **New → Web Service** y conecta el repositorio.

| Campo | Valor |
| --- | --- |
| Name | `werememberyou-api` (determina la URL) |
| Branch | `feature/ui-group-paciente` |
| Root Directory | `wry_backend` |
| Runtime | Docker |
| Instance Type | Free |
| Health Check Path | `/up` |

Si Render no detecta el Dockerfile, en **Settings** pon **Dockerfile Path** a `./Dockerfile` (relativo a `wry_backend`).

> Alternativa: con `render.yaml` en la raíz del repo puedes crear todo desde **New → Blueprint**. Los valores marcados con `sync: false` se piden al crear el blueprint.

### Cambiar la rama de despliegue

Cuando el trabajo pase a otra rama:

1. En Render, abre el servicio **werememberyou-api**.
2. Ve a **Settings → Build & Deploy → Branch** y escribe la nueva rama.
3. Guarda los cambios. Render redespliega la rama nueva.
4. Actualiza `branch` en `render.yaml` y en esta guía para que coincidan.
5. Haz push de las migraciones en esa rama. `AUTORUN_ENABLED=true` las aplica al arrancar.

Si la rama configurada en Render no coincide con la que subes, el push no despliega y las tablas nuevas no se crean. Tras cada despliegue comprueba `/up` y crea una tarea de prueba.

## 3. Variables de entorno

En **Environment → Add from .env** pega la plantilla `.env.render.example` y completa los valores:

```env
APP_NAME=WeRememberYou
APP_ENV=production
APP_DEBUG=false
APP_KEY=base64:...
APP_URL=https://TU-SERVICIO.onrender.com
APP_LOCALE=es
APP_FALLBACK_LOCALE=en
LOG_CHANNEL=stderr
LOG_LEVEL=error

PORT=8080
AUTORUN_ENABLED=true
AUTORUN_LARAVEL_MIGRATION_TIMEOUT=60

DB_CONNECTION=mysql
DB_HOST=TU-HOST.tidbcloud.com
DB_PORT=4000
DB_DATABASE=werememberyou
DB_USERNAME=TU-PREFIJO.root
DB_PASSWORD=TU-CONTRASENA
MYSQL_ATTR_SSL_CA=/etc/ssl/certs/ca-certificates.crt

SESSION_DRIVER=database
CACHE_STORE=database
QUEUE_CONNECTION=database
```

Notas:

- `APP_KEY` se genera en local con `php artisan key:generate --show` dentro de `wry_backend`.
- `APP_URL` debe ser la URL real que asigne Render; si cambia, actualízala y guarda.
- `MYSQL_ATTR_SSL_CA` apunta al almacén de certificados de Debian que ya incluye la imagen. No hace falta descargar el CA de TiDB.
- `AUTORUN_ENABLED=true` ejecuta `storage:link`, `migrate --force` y `optimize` al arrancar. En Free no existe Pre-Deploy Command.
- En el panel de Render los valores se pegan sin comillas. Si usas un `.env` local, entrecomilla los valores con `#`, espacios o caracteres especiales.

## 4. Desplegar

1. Haz commit y push de los archivos nuevos a la rama configurada.
2. Render reconstruye automáticamente. Si ya intentaste desplegar antes, usa **Manual Deploy → Deploy latest commit**.
3. En **Logs** comprueba que aparecen el `composer install`, el arranque de Nginx/PHP-FPM y las migraciones.

## 5. Verificar

```powershell
curl.exe -i https://TU-SERVICIO.onrender.com/up
```

Debe devolver `200`. La raíz `/` devuelve un JSON con `status: ok`.

Si el servicio llevaba 15 minutos sin tráfico, la primera petición tarda aproximadamente un minuto mientras despierta.

## 6. Crear el usuario administrador

El registro público crea siempre usuarios con rol `u`. Para tener un administrador:

1. Regístrate por API:

   ```powershell
   curl.exe -X POST "https://TU-SERVICIO.onrender.com/api/register" `
     -H "Content-Type: application/json" `
     -H "Accept: application/json" `
     -d "{\"name\":\"Tu Nombre\",\"email\":\"tu@email.com\",\"password\":\"Clave123\",\"password_confirmation\":\"Clave123\"}"
   ```

2. En TiDB **SQL Editor**:

   ```sql
   USE werememberyou;
   UPDATE users SET role = 'a' WHERE email = 'tu@email.com';
   ```

3. Vuelve a iniciar sesión para obtener un token nuevo:

   ```powershell
   curl.exe -X POST "https://TU-SERVICIO.onrender.com/api/login" `
     -H "Content-Type: application/json" `
     -H "Accept: application/json" `
     -d "{\"email\":\"tu@email.com\",\"password\":\"Clave123\"}"
   ```

No uses `php artisan db:seed`: el seeder actual referencia `email_verified_at`, columna que no existe.

## 7. Conectar Flutter

`lib/config/api_config.dart` lee la URL de `API_BASE_URL` y, si no se indica, mantiene los valores locales de siempre:

```bash
flutter run --dart-define=API_BASE_URL=https://TU-SERVICIO.onrender.com/api
```

Para compilar un APK contra la nube:

```bash
flutter build apk --dart-define=API_BASE_URL=https://TU-SERVICIO.onrender.com/api
```

## 8. Actualizaciones

Cada push a la rama desplegada lanza un nuevo deploy. Al arrancar, `AUTORUN_ENABLED` aplica las migraciones pendientes y vuelve a cachear la configuración.

Para cambiar variables de entorno, edítalas en Render y guarda; el servicio se reinicia solo.

## Problemas frecuentes

| Síntoma | Causa probable | Solución |
| --- | --- | --- |
| `no open ports detected` o 502 | El contenedor no escucha donde Render espera | Revisa `PORT=8080`, `Root Directory=wry_backend` y el Dockerfile |
| `SSL connection error` o `CA certificate not found` | Falta el CA o la ruta no existe | Comprueba `MYSQL_ATTR_SSL_CA=/etc/ssl/certs/ca-certificates.crt` |
| `Unknown database 'werememberyou'` | La base no se creó | Ejecuta `CREATE DATABASE werememberyou;` en TiDB |
| `Access denied for user` | Usuario/contraseña incorrectos o IP bloqueada | Copia el usuario con prefijo `*.root`; revisa la IP allowlist |
| 500 sin detalles en la respuesta | `APP_DEBUG=false` | Mira **Logs** en Render; `LOG_CHANNEL=stderr` está configurado |
| La primera petición tarda ~1 min | El servicio Free estaba dormido | Es normal; se despierta con la petición |
| `429 Too Many Requests` | Límite de 10 peticiones/minuto en login, registro o link de paciente | Espera un minuto o ajusta el `throttle` en `routes/api.php` |

## Límites del plan Free

- El servicio se apaga tras 15 minutos sin tráfico y tarda ~1 minuto en despertar.
- 512 MB de RAM y 0,1 CPU.
- Disco efímero: no hay subida de archivos ni persistencia local. Sesiones y caché van a la base de datos.
- Sin SSH ni comandos one-off; las migraciones se ejecutan con `AUTORUN_ENABLED`.
- 750 horas de instancia al mes.
- TiDB Starter: 5 GiB de almacenamiento y 50 millones de Request Units al mes.

## Seguridad

- `APP_DEBUG=false` en producción.
- Las rutas `/api/admin/*` exigen rol `a` mediante `EnsureUserIsAdmin`; el resto recibe `403`.
- `/api/register`, `/api/login` y `/api/patient/link` están limitados a 10 peticiones por minuto e IP.
- No subas `.env` ni contraseñas al repositorio. `.dockerignore` excluye `.env`.
- Si una contraseña se comparte por un canal inseguro, resetéala en TiDB y actualiza `DB_PASSWORD` en Render.
