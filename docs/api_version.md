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


Las rutas `/api/admin/*` requieren un token de un usuario con `role = 'a'`. Si el token es válido pero el usuario no es administrador, la API responde `403` con `message`. Los endpoints públicos `/api/register`, `/api/login` y `/api/patient/link` aceptan como máximo 10 peticiones por minuto e IP; al superar el límite devuelven `429`.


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