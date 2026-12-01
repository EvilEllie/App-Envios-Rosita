# Proyecto: Cotizador de Paquetería 💌

Aplicación web para cotizar envíos de paquetes consumiendo la API del profesor. Cada cotización se calcula y se guarda en el servidor; la app solo envía los datos, muestra resultados y administra la sesión del usuario.

La documentación completa de la API está en `DOCUMENTACION_API.md` en esta misma carpeta. **Léela antes de escribir código** y respétala al pie de la letra (rutas, nombres de campos, códigos de respuesta).

---

## 1. Tecnología

- HTML, CSS y JavaScript puro (vanilla). Sin frameworks, sin librerías de UI, sin npm ni paso de compilación.
- Debe funcionar abriendo `index.html` y poder publicarse tal cual en Netlify o GitHub Pages.
- Peticiones con `fetch` y `async/await`.
- Se permiten Google Fonts para las tipografías retro.
- Estructura sugerida:
  ```
  index.html
  css/estilos.css
  js/api.js        (todas las llamadas a la API)
  js/app.js        (pantallas, eventos y lógica de la interfaz)
  img/             (íconos propios en SVG si se necesitan)
  ```

---

## 2. La API

- **URL base:** `https://api-paqueteria.onrender.com` (la documentación trae `<TU-SERVICIO>` en los ejemplos; usa esta URL real). Guárdala en una sola constante.
- Todo es JSON. Las respuestas traen `"ok": true` o `"ok": false`. En los errores el mensaje viene en `error` y a veces también en `errors` (arreglo).
- Autenticación con JWT: después del login se manda `Authorization: Bearer <token>` en cada petición protegida. El token dura 7 días.
- **El servidor está en Render gratis:** si estuvo inactivo, la primera petición tarda de 20 a 50 segundos. Al abrir la app, haz un `GET /health` para despertarlo y, mientras cualquier petición tarde, muestra un estado de carga bonito (por ejemplo, una barra de progreso estilo Windows viejito con el texto "Despertando al servidor...") en lugar de dejar la pantalla congelada.

### Endpoints que la app debe usar (todos)

| Método | Ruta | Uso en la app |
| --- | --- | --- |
| GET | `/health` | Despertar y verificar el servidor al cargar |
| POST | `/api/auth/login` | Iniciar sesión |
| GET | `/api/perfil` | Ver mis datos |
| PATCH | `/api/perfil` | Editar mis datos |
| PATCH | `/api/perfil/password` | Cambiar contraseña |
| GET | `/api/cotizaciones/tarifas` | Mostrar las tarifas vigentes |
| POST | `/api/cotizaciones/simular` | Vista previa del costo sin guardar |
| POST | `/api/cotizaciones` | Guardar una cotización |
| GET | `/api/cotizaciones` | Listar mis cotizaciones |
| GET | `/api/cotizaciones/:id` | Ver el detalle de una |
| PATCH | `/api/cotizaciones/:id` | Editar una (la API recalcula todo) |
| DELETE | `/api/cotizaciones/:id` | Eliminar una |

La respuesta de `/api/cotizaciones/tarifas` no viene documentada: haz una petición real primero para ver su forma y muéstrala de manera legible.

### Datos que se envían (validar ANTES de mandar)

| Campo | Tipo | Regla |
| --- | --- | --- |
| `largo`, `alto`, `ancho` | número | mayor a 0 (cm), se manda como número, no como texto |
| `tipo_envio` | texto | `"Express"` o `"Basico"` |
| `region_envio` | texto | `"Nacional"` o `"Internacional"` |
| `numero_paquetes` | entero | mayor o igual a 1 |
| `referencia` | texto | opcional, máximo 200 caracteres |
| `password_nueva` | texto | mínimo 6 caracteres |
| `email` | texto | formato de correo válido |

- Convierte los valores de los inputs al tipo correcto (`Number`, `parseInt`) antes de armar el JSON.
- Si algo no es válido, avisa en la interfaz y no mandes la petición. Aun así, si la API devuelve error, muestra su mensaje.
- **La app NO calcula costos.** Todos los importes (peso volumétrico, peso cobrable, subtotal, IVA, total) los calcula la API. Solo se muestran.

### Manejo de respuestas

| Código | Qué hacer |
| --- | --- |
| 200 / 201 | Mostrar el resultado y un aviso de éxito con el `message` de la API |
| 400 | Mostrar `error` o la lista de `errors` en un cuadro de diálogo de error |
| 401 | Borrar el token guardado y regresar al login con el aviso "Tu sesión expiró" (si pasa en el login, mostrar "Credenciales inválidas") |
| 403 | Diálogo de "Acceso denegado" |
| 404 | Avisar que la cotización no existe y refrescar la lista |
| 500 o error de red | Mensaje genérico de "Algo salió mal, intenta más tarde" |

Centraliza esto en una sola función de `api.js` que haga el `fetch`, agregue el token, interprete el código y regrese los datos o lance el error.

---

## 3. Funcionalidades

### Inicio de sesión
- Usuario y contraseña (el usuario es el número de control).
- Guardar el `token` y los datos del usuario en `localStorage`.
- Si ya hay token al abrir la app, entrar directo sin pedir login otra vez.
- Botón de cerrar sesión que borra todo lo guardado.
- Después del primer login, si la contraseña sigue siendo el número de control, sugerir cambiarla en cada login exitoso hasta que la cambie.

### Nueva cotización
- Formulario con todos los campos de la tabla de datos (selects para tipo y región).
- Botón **"Calcular"** → `POST /simular` y muestra el desglose sin guardar.
- Botón **"Guardar cotización"** → `POST /api/cotizaciones`, aviso de éxito y la cotización aparece en la lista.
- El desglose muestra: peso volumétrico unitario y total, peso cobrable, costo base, costo por peso, extra por tipo de envío, extra por región, subtotal, IVA y total.

### Mis cotizaciones
- Tabla con: ID, fecha, referencia, tipo, región, paquetes y total.
- Por cada fila: **Ver**, **Editar** y **Eliminar**.
- **Ver** → `GET /:id` con el desglose completo.
- **Editar** → formulario precargado, se manda con `PATCH` y se muestra el nuevo total recalculado.
- **Eliminar** → pedir confirmación con un diálogo propio estilo Windows viejito (no usar `alert` ni `confirm` del navegador) y luego `DELETE`.
- Si no hay cotizaciones, un mensaje lindo de lista vacía.

### Mi perfil
- Mostrar los datos del usuario. `numero_control` es solo lectura.
- Editar nombre, correo, teléfono, dirección, ciudad, estado y código postal con `PATCH /api/perfil` (mandar solo lo que cambió).
- Cambiar contraseña: contraseña actual, nueva y confirmar nueva. Validar que la nueva y la confirmación coincidan y que tenga al menos 6 caracteres.

### Tarifas
- Ventana que muestra las tarifas que devuelve la API.

### Registro de peticiones
- Una ventana tipo "consola" o "Bloc de notas" que va guardando cada petición de la sesión: método, ruta, código de respuesta, JSON enviado y JSON recibido.
- **Nunca mostrar el token completo ni contraseñas**: el token se recorta (ej. `eyJhbG...`) y las contraseñas se muestran como `******`.
- Sirve para explicar en la exposición qué se manda y qué regresa la API.

### Formato
- Dinero en pesos mexicanos: `$982.52 MXN` (usar `toLocaleString("es-MX")`).
- Fechas legibles en español.

---

## 4. Diseño: rosita + Windows viejito 🌸

Estética de **Windows 95/98 combinada con los blogs personales de principios de los 2000**, pero toda en **tonos rosas**. Linda, femenina, un poco kitsch, pero ordenada y fácil de usar.

### Elementos clave
- **Escritorio:** al iniciar sesión se ve un "escritorio" con fondo rosa con patrón (cuadritos, corazoncitos o estrellitas en mosaico) e íconos para abrir cada sección: Nueva cotización, Mis cotizaciones, Mi perfil, Tarifas y Registro.
- **Ventanas:** cada sección es una ventana con barra de título en degradado rosa (de rosa fuerte a rosa claro), título a la izquierda y botones de minimizar/maximizar/cerrar a la derecha. Si se puede sin complicar mucho el código, que las ventanas se puedan arrastrar.
- **Barra de tareas** abajo con botón de inicio (con un corazón o ícono propio, no el logo de Windows), las ventanas abiertas y un reloj.
- **Login:** una ventanita centrada tipo "Bienvenida a Windows" en versión rosa.
- **Botones e inputs** con borde biselado 3D (claro arriba e izquierda, oscuro abajo y derecha), que se "hundan" al dar clic.
- **Diálogos** de error, éxito y confirmación con ícono, mensaje y botón "Aceptar", como los cuadros de diálogo clásicos.
- **Barra de progreso** de bloquecitos para la carga.
- **Tablas** con encabezado biselado y filas alternadas en rosa muy claro.
- Toques de blog viejito con moderación: algún texto con brillito, cursor personalizado de corazón, algún sticker o "blinkie" hecho con CSS. Que adornen sin estorbar.

### Paleta sugerida
- Fondo escritorio: `#f9c5d8`
- Ventana / superficie: `#fde4ee`
- Barra de título: degradado `#d6336c` → `#f783ac`
- Borde claro: `#ffffff` · Borde oscuro: `#a3375f`
- Texto: `#3b1f2b`
- Acento: `#ff69b4`

### Tipografía
- Fuente pixelada o tipo sistema viejito para títulos y botones (por ejemplo **"Pixelify Sans"** o **"VT323"** de Google Fonts).
- Texto general legible (puede ser `Tahoma`, `Verdana` o similar) en tamaño cómodo, no diminuto.

### Reglas de diseño
- Sin textos de relleno, notas de ayuda innecesarias ni pies de página tipo "Prototipo" o "Hecho para la materia...".
- Debe verse bien en celular: en pantallas chicas las ventanas ocupan todo el ancho y el escritorio se acomoda en una cuadrícula.
- Todos los íconos e imágenes deben ser propios (SVG o CSS). No usar logos ni imágenes de Microsoft.

---

## 5. Estilo de código

- Nombres de funciones y variables sencillos y en español (`iniciarSesion`, `guardarCotizacion`, `mostrarError`).
- Acceso a propiedades con notación de corchetes: `datos["token"]`, `cotizacion["total"]`.
- **No usar template literals** (comillas invertidas). Concatenar con `+`.
- Poca abstracción: código directo y fácil de seguir, sin clases ni patrones complicados.
- Casi sin comentarios; solo cuando algo de verdad lo necesite.
- Cuando entregues cambios, dame los archivos completos.

---

## 6. Forma de trabajar

1. Lee `DOCUMENTACION_API.md` y este archivo.
2. Antes de escribir código, **propón un plan**: pantallas, archivos y orden de construcción. Espera mi visto bueno.
3. Construye por etapas y avísame al terminar cada una para probarla:
   1. Estructura, estilos base (escritorio, ventanas, botones) y login.
   2. Nueva cotización (calcular y guardar).
   3. Lista, detalle, editar y eliminar.
   4. Perfil y cambio de contraseña.
   5. Tarifas, registro de peticiones y detalles visuales.
4. Puedes probar la API con `curl`. Si necesitas credenciales para probar, pídemelas en el momento. **Nunca escribas usuario, contraseña ni token en ningún archivo del proyecto.**
5. Al final, revisa que todos los endpoints de la tabla se usen y que cada código de error se maneje como dice la sección 2.
