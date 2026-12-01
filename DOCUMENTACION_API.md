# Guía para Consumir la API de Cotizaciones de Paquetería


> **URL Base del Servicio:** `https://api-paqueteria.onrender.com/`  
> **Formato de intercambio:** `JSON` (`Content-Type: application/json`)  
> **Acceso CORS:** Permitido desde cualquier origen (`*`)

---

## 1. Inicio Rápido (3 pasos)

1. **Inicia sesión** en `POST /api/auth/login` con tu número de control (como `usuario` y `password` inicial).
2. **Guarda el `token`** que devuelve la respuesta (por ejemplo, en `localStorage` o estado de tu app).
3. **Envía el `token` en cada petición** usando el encabezado:
   ```http
   Authorization: Bearer TU_TOKEN_AQUI
   ```

> **Nota sobre tus credenciales:** Tu usuario y contraseña inicial son tu **número de control** (ejemplo: `23220009` o `C22224037`). Se recomienda cambiar tu contraseña después de tu primer inicio de sesión usando `PUT /api/perfil/password`.  
> **Nota sobre servidor en Render (plan gratuito):** Si la API no ha recibido peticiones en varios minutos, la primera solicitud puede tardar entre 20 y 50 segundos en responder mientras el servidor se activa.

---

## 2. Resumen de Endpoints

| Método | Ruta | ¿Requiere Token? | Descripción |
| :--- | :--- | :---: | :--- |
| `GET` | `/health` | No | Verifica si el servidor está activo. |
| `POST` | `/api/auth/login` | No | Inicia sesión y obtiene el token JWT. |
| `GET` | `/api/perfil` | Sí | Consulta tus datos personales. |
| `PUT` / `PATCH` | `/api/perfil` | Sí | Actualiza tus datos personales. |
| `PUT` / `PATCH` | `/api/perfil/password` | Sí | Cambia tu contraseña. |
| `GET` | `/api/cotizaciones/tarifas` | Sí | Consulta las tarifas aplicadas por la API. |
| `POST` | `/api/cotizaciones/simular` | Sí | Calcula una cotización sin guardarla. |
| `GET` | `/api/cotizaciones` | Sí | Lista únicamente tus cotizaciones guardadas. |
| `GET` | `/api/cotizaciones/:id` | Sí | Consulta el detalle de una cotización tuya. |
| `POST` | `/api/cotizaciones` | Sí | Calcula y registra una nueva cotización. |
| `PUT` / `PATCH` | `/api/cotizaciones/:id` | Sí | Edita una cotización tuya y recalcula costos. |
| `DELETE` | `/api/cotizaciones/:id` | Sí | Elimina una cotización tuya. |

---

## 3. Reglas de Cotización (Calculadas por la API)

Tu aplicación solo necesita enviar las dimensiones y opciones del envío; la API valida los datos y calcula automáticamente todos los importes:

- **Parámetros obligatorios**:
  - `largo`, `alto`, `ancho`: números mayores a `0` (en cm).
  - `tipo_envio`: `"Express"` o `"Basico"` *(acepta mayúsculas/minúsculas y `"Básico"` con acento)*.
  - `region_envio`: `"Nacional"` o `"Internacional"`.
  - `numero_paquetes`: entero mayor o igual a `1`.
  - `referencia` *(opcional)*: texto descriptivo (máx. 200 caracteres).
- **Fórmula aplicada en el servidor**:
  - Peso volumétrico unitario: `(largo * alto * ancho) / 5000`
  - Peso cobrable (kg): `Math.ceil(peso_volumetrico_unitario * numero_paquetes)` *(redondeado al entero superior)*
  - Costo base: `$99`
  - Costo por kg volumétrico: `$50` por cada kg cobrable
  - Extra envío `Express`: `+$149` (`Basico`: `+$0`)
  - Extra región `Internacional`: `+$399` (`Nacional`: `+$0`)
  - IVA: `16%` sobre el subtotal

---

## 4. Detalle de Peticiones y Respuestas

Todas las respuestas devuelven JSON con la bandera `"ok": true` (éxito) o `"ok": false` (error).

### A. Iniciar sesión — `POST /api/auth/login`

**Request Body:**
```json
{
  "usuario": "23220009",
  "password": "23220009"
}
```

**Respuesta `200 OK`:**
```json
{
  "ok": true,
  "message": "Inicio de sesión exitoso.",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": "7d",
  "user": {
    "id": 1,
    "numero_control": "23220009",
    "nombre_completo": "ANFOSO MEZA FRANCISCO EMILIANO",
    "email": null,
    "telefono": null,
    "direccion": null,
    "ciudad": null,
    "estado": null,
    "codigo_postal": null,
    "created_at": "2026-11-27 15:20:00",
    "updated_at": "2026-11-27 15:20:00"
  }
}
```

**Posibles errores:**
- `400`: Faltan `usuario` o `password`.
- `401`: `{ "ok": false, "error": "Credenciales inválidas o usuario no autorizado." }`

---

### B. Consultar y Editar Perfil — `/api/perfil`

> Requiere header `Authorization: Bearer <TOKEN>`.

**1. Consultar perfil (`GET /api/perfil`) — Respuesta `200 OK`:**
```json
{
  "ok": true,
  "user": {
    "id": 1,
    "numero_control": "23220009",
    "nombre_completo": "ANFOSO MEZA FRANCISCO EMILIANO",
    "email": "correo@ejemplo.com",
    "telefono": "8331234567",
    "direccion": "Av. Hidalgo 100",
    "ciudad": "Tampico",
    "estado": "Tamaulipas",
    "codigo_postal": "89000",
    "created_at": "2026-11-27 15:20:00",
    "updated_at": "2026-11-27 15:35:00"
  }
}
```

**2. Actualizar datos personales (`PUT /api/perfil` o `PATCH /api/perfil`):**

*Request Body (envía solo los campos que quieras actualizar; `numero_control` no se modifica):*
```json
{
  "nombre_completo": "ANFOSO MEZA FRANCISCO EMILIANO",
  "email": "correo@ejemplo.com",
  "telefono": "8331234567",
  "direccion": "Av. Hidalgo 100",
  "ciudad": "Tampico",
  "estado": "Tamaulipas",
  "codigo_postal": "89000"
}
```

*Respuesta `200 OK`:* devuelve `{ "ok": true, "message": "Datos personales actualizados correctamente.", "user": { ... } }`.  
*Error `400`:* si el correo tiene formato inválido o algún campo no es texto válido.

**3. Cambiar contraseña (`PUT /api/perfil/password` o `PATCH /api/perfil/password`):**

*Request Body (`password_nueva` mínimo 6 caracteres):*
```json
{
  "password_actual": "23220009",
  "password_nueva": "MiNuevaClave2026"
}
```

*Respuesta `200 OK`:*
```json
{
  "ok": true,
  "message": "Contraseña actualizada correctamente."
}
```
*Posibles errores:* `400` (nueva contraseña menor a 6 caracteres) · `401` (contraseña actual incorrecta).

---

### C. Cotizaciones — `/api/cotizaciones`

> Requiere header `Authorization: Bearer <TOKEN>`. Cada usuario solo puede ver, editar y eliminar sus propias cotizaciones.

**1. Registrar cotización (`POST /api/cotizaciones`):**

*Request Body:*
```json
{
  "largo": 30,
  "alto": 20,
  "ancho": 10,
  "tipo_envio": "Express",
  "region_envio": "Internacional",
  "numero_paquetes": 3,
  "referencia": "Pedido #101"
}
```

*Respuesta `201 Created`:*
```json
{
  "ok": true,
  "message": "Cotización registrada correctamente.",
  "cotizacion": {
    "id": 1,
    "user_id": 1,
    "largo": 30,
    "alto": 20,
    "ancho": 10,
    "tipo_envio": "Express",
    "region_envio": "Internacional",
    "numero_paquetes": 3,
    "peso_volumetrico_unitario": 1.2,
    "peso_volumetrico_total": 3.6,
    "peso_cobrable_kg": 4,
    "costo_base": 99,
    "costo_peso_volumetrico": 200,
    "costo_extra_envio": 149,
    "costo_extra_region": 399,
    "subtotal": 847,
    "iva": 135.52,
    "total": 982.52,
    "referencia": "Pedido #101",
    "created_at": "2026-11-27 15:40:00",
    "updated_at": "2026-11-27 15:40:00"
  }
}
```

**2. Simular cotización sin guardar (`POST /api/cotizaciones/simular`):**
Recibe el mismo Body que `POST /api/cotizaciones` y responde `200 OK` con `{ "ok": true, "simulacion": { ... } }`.

**3. Consultar todas mis cotizaciones (`GET /api/cotizaciones`):**
```json
{
  "ok": true,
  "total_registros": 1,
  "cotizaciones": [
    {
      "id": 1,
      "user_id": 1,
      "largo": 30,
      "alto": 20,
      "ancho": 10,
      "tipo_envio": "Express",
      "region_envio": "Internacional",
      "numero_paquetes": 3,
      "peso_volumetrico_unitario": 1.2,
      "peso_volumetrico_total": 3.6,
      "peso_cobrable_kg": 4,
      "costo_base": 99,
      "costo_peso_volumetrico": 200,
      "costo_extra_envio": 149,
      "costo_extra_region": 399,
      "subtotal": 847,
      "iva": 135.52,
      "total": 982.52,
      "referencia": "Pedido #101",
      "created_at": "2026-11-27 15:40:00",
      "updated_at": "2026-11-27 15:40:00"
    }
  ]
}
```

**4. Consultar una cotización por ID (`GET /api/cotizaciones/:id`):**
- `200 OK`: `{ "ok": true, "cotizacion": { ... } }`
- `403 Forbidden`: si la cotización pertenece a otro usuario.
- `404 Not Found`: si el ID no existe.

**5. Editar una cotización (`PUT` o `PATCH /api/cotizaciones/:id`):**
- `PUT`: requiere todos los parámetros obligatorios.
- `PATCH`: permite enviar solo los campos a modificar (por ejemplo, `{ "tipo_envio": "Basico", "numero_paquetes": 2 }`).
- En ambos casos, la API **recalcula automáticamente** peso, subtotal, IVA y total, y responde `200 OK` con `{ "ok": true, "message": "Cotización actualizada correctamente.", "cotizacion": { ... } }`.

**6. Eliminar una cotización (`DELETE /api/cotizaciones/:id`):**
- `200 OK`: `{ "ok": true, "message": "Cotización eliminada correctamente.", "id": 1 }`
- `403 Forbidden`: si intentas borrar la cotización de otro usuario.
- `404 Not Found`: si el ID no existe.

---

## 5. Manejo de Errores en tu Frontend

| Código | Qué significa | Qué debe hacer tu app |
| :--- | :--- | :--- |
| `400` | Datos faltantes o inválidos / JSON mal formado | Mostrar el mensaje `data.error` (o `data.errors`) al usuario. |
| `401` | Sin token, token expirado/inválido o login incorrecto | Limpiar el token guardado y redirigir a la pantalla de Login. |
| `403` | Recurso pertenece a otro usuario | Mostrar mensaje de acceso denegado. |
| `404` | Cotización o ruta no encontrada | Actualizar la lista local o notificar que no existe. |
| `500` | Error del servidor | Mostrar mensaje genérico e intentar más tarde. |

Ejemplo de estructura de error devuelta por la API:
```json
{
  "ok": false,
  "error": "largo debe ser un número mayor a 0 (en cm).",
  "errors": ["largo debe ser un número mayor a 0 (en cm)."]
}
```

---

## 6. Ejemplos de Integración

### JavaScript (`fetch`)

```javascript
const BASE_URL = "https://<TU-SERVICIO>.onrender.com";

// 1. Login y obtención de token
async function iniciarSesion(usuario, password) {
  const res = await fetch(`${BASE_URL}/api/auth/login`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ usuario, password }),
  });
  const data = await res.json();
  if (!res.ok) throw new Error(data.error);

  localStorage.setItem("token", data.token);
  return data.user;
}

// 2. Crear una cotización
async function crearCotizacion(datosEnvio) {
  const token = localStorage.getItem("token");
  const res = await fetch(`${BASE_URL}/api/cotizaciones`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(datosEnvio),
  });
  const data = await res.json();
  if (!res.ok) throw new Error(data.error);

  return data.cotizacion;
}

// 3. Listar mis cotizaciones
async function obtenerMisCotizaciones() {
  const token = localStorage.getItem("token");
  const res = await fetch(`${BASE_URL}/api/cotizaciones`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  const data = await res.json();
  if (!res.ok) throw new Error(data.error);

  return data.cotizaciones;
}
```

### Postman / Thunder Client
1. Crea una petición `POST` a `https://<TU-SERVICIO>.onrender.com/api/auth/login` con Body **raw -> JSON**.
2. Copia el valor de `token` de la respuesta.
3. En las demás peticiones ve a la pestaña **Authorization** -> selecciona **Bearer Token** y pega el token.
