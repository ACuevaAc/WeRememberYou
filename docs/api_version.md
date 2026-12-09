## API actual

| Método | Ruta completa | Acceso | Qué hace |
| --- | --- | --- | --- |
| POST | `/api/register` | Público | Registra un usuario y devuelve un token. |
| POST | `/api/login` | Público | Inicia sesión y devuelve un token. |
| POST | `/api/logout` | Token | Borra el token usado en la petición. |
| GET | `/api/admin/users` | Token admin | Lista usuarios cuyo rol no es `a`. |
| PATCH | `/api/admin/users/{id}/toggle-active` | Token admin | Invierte `is_active`. |
| PUT | `/api/admin/users/{id}` | Token admin | Edita un usuario. |
| DELETE | `/api/admin/users/{id}` | Token admin | Elimina un usuario. |
| POST | `/api/groups/create-patient` | Token cuidador | Crea un paciente y su grupo familiar; devuelve el PIN/QR (`invite_code`). |
| POST | `/api/groups/join` | Token cuidador | Une al cuidador a un grupo con un `invite_code`. |
| GET | `/api/groups/my-groups` | Token cuidador | Lista los grupos del cuidador con el filtro RGPD. |
| POST | `/api/patient/link` | Público | Vincula el dispositivo del paciente con un `invite_code` y devuelve su token. |
| GET | `/api/task-templates` | Token | Lista las plantillas de tareas. |
| GET | `/api/groups/{group}/patients/{patient}/tasks` | Token miembro | Lista las tareas del paciente en el grupo. |
| POST | `/api/groups/{group}/patients/{patient}/tasks` | Token miembro | Crea una tarea (plantilla o test) para el paciente. |
| DELETE | `/api/tasks/{task}` | Token creador/propietario | Elimina una tarea. |
| GET | `/api/patient/tasks` | Token paciente | Lista las tareas del paciente vinculado. |
| POST | `/api/tasks/{task}/executions` | Token paciente | Registra una tarea como hecha u omitida. |


Las rutas `/api/admin/*` requieren un token de un usuario con `role = 'a'`. Si el token es válido pero el usuario no es administrador, la API responde `403` con `message`. Las rutas de `/api/groups/*` requieren el token de un usuario con `role = 'u'`; pacientes y administradores reciben `403`. Los endpoints públicos `/api/register`, `/api/login` y `/api/patient/link` aceptan como máximo 10 peticiones por minuto e IP; al superar el límite devuelven `429`.

### Grupos familiares y vinculación

Un cuidador (`role = 'u'`) crea un paciente (`role = 'p'`) y automáticamente se genera un grupo familiar. El creador queda como propietario (`is_owner = true`); los cuidadores que se unen con el `invite_code` quedan como invitados (`is_owner = false`). El `invite_code` sirve para invitar a más cuidadores y para vincular el dispositivo del paciente por QR/PIN.

`GET /api/groups/my-groups` aplica el filtro RGPD: el propietario recibe `phone` y `medical_notes`; el invitado los recibe como `null`. El `invite_code` solo se incluye para el propietario.


### Peticiones y respuestas

| Ruta | Cuerpo de la petición | Respuesta correcta | Errores relevantes |
| --- | --- | --- | --- |
| `POST /api/register` | `name`, `email`, `password`, `password_confirmation`; `phone` opcional | `201`: `message`, `access_token`, `token_type`, `user` | `422` por datos inválidos. El rol asignado es siempre `u`. |
| `POST /api/login` | `email`, `password` | `200`: `message`, `access_token`, `token_type`, `user` | `401` por credenciales incorrectas; `403` si la cuenta está desactivada; `422` por datos inválidos. |
| `POST /api/logout` | Sin cuerpo | `200`: `message` | `401` sin token válido. |
| `GET /api/admin/users` | Sin cuerpo | `200`: array de usuarios no administradores | `401` sin token válido; `403` si el usuario no es administrador. No hay paginación ni filtros. |
| `PATCH /api/admin/users/{id}/toggle-active` | Sin cuerpo | `200`: `message`, `user` | `403` si el usuario no es administrador o la cuenta objetivo es administradora; `404` si no existe el usuario. |
| `PUT /api/admin/users/{id}` | Cualquiera de estos campos: `name`, `email`, `phone`, `role` | `200`: `message`, `user` | `403` si el usuario no es administrador o la cuenta objetivo es administradora; `404` si no existe; `422` si los datos no son válidos. `role` admite `u` o `p`. |
| `DELETE /api/admin/users/{id}` | Sin cuerpo | `200`: `message` | `403` si el usuario no es administrador o la cuenta objetivo es administradora; `404` si no existe el usuario. |
| `POST /api/groups/create-patient` | `patient_name` obligatorio; `patient_phone` y `medical_notes` opcionales | `201`: `message`, `invite_code`, `group`, `patient` | `401` sin token; `403` si el usuario no es cuidador; `422` si falta `patient_name`. |
| `POST /api/groups/join` | `invite_code` | `200`: `message`, `group_name` | `401` sin token; `403` si el usuario no es cuidador; `400` si ya pertenece al grupo; `422` si el código no existe. |
| `GET /api/groups/my-groups` | Sin cuerpo | `200`: array de grupos (`group_id`, `group_name`, `role_in_group`, `patient`); `invite_code` solo para el propietario | `401` sin token. |
| `POST /api/patient/link` | `invite_code` | `200`: `message`, `access_token`, `token_type`, `user` (rol `p`) | `403` si el paciente está desactivado; `422` si el código no existe; `429` por límite de peticiones. |
| `GET /api/task-templates` | Sin cuerpo | `200`: array de plantillas (`id`, `title`, `category`, `instructions`, `duration_minutes`) | `401` sin token. |
| `GET /api/groups/{group}/patients/{patient}/tasks` | Sin cuerpo | `200`: array de tareas con `options` y `latest_execution` | `401` sin token; `403` si no es miembro; `404` si el paciente no es del grupo. |
| `POST /api/groups/{group}/patients/{patient}/tasks` | `type`; si `template`: `template_id`; si `quiz`: `title`, `category`, `options` (2-4, una correcta), `image_base64` e `instructions` opcionales | `201`: tarea creada | `401` sin token; `403` si no es miembro; `422` por datos inválidos. |
| `DELETE /api/tasks/{task}` | Sin cuerpo | `200`: `message` | `401` sin token; `403` si no es creador ni propietario. |
| `GET /api/patient/tasks` | Sin cuerpo | `200`: array de tareas del paciente | `401` sin token. |
| `POST /api/tasks/{task}/executions` | `status` (`done`/`skipped`); `answered_option_id` en tests hechos | `201`: ejecución | `401` sin token; `403` si la tarea es de otro paciente; `422` por datos inválidos. |

En el registro, `name` y `email` son obligatorios; el email debe ser único. La contraseña debe tener al menos 6 caracteres y coincidir con `password_confirmation`. La respuesta `user` del registro incluye los campos visibles del modelo, como `id`, `name`, `email`, `phone`, `role`, `is_active` y fechas. La respuesta `user` del login incluye `id`, `name`, `email`, `phone`, `role` e `is_active`. Ninguna respuesta del modelo muestra `password` ni `remember_token`.

Ejemplo de inicio de sesión:

```http
POST /api/login
Content-Type: application/json
Accept: application/json

{"email":"sema@example.com","password":"123456"}
```

```json
{
  "message": "Inicio de sesión correcto.",
  "access_token": "<token>",
  "token_type": "Bearer",
  "user": {"id": 2, "name": "Josema", "email": "sema@example.com", "phone": null, "role": "u", "is_active": true}
}
```

Los errores de validación (`422`) devuelven `message` y `errors`.

## Cuándo registrar un cambio

Se añade una entrada al crear, eliminar o modificar una ruta o un método HTTP; al cambiar campos o tipos JSON, validaciones, códigos de respuesta, permisos o comportamiento visible. Los cambios internos que no afectan al cliente no necesitan una entrada.