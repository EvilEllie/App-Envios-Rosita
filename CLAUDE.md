# Proyecto: Paquetería Rosita (versión Flutter) 💌

App en **Flutter/Dart** para cotizar envíos de paquetes consumiendo la API del profesor. Es la versión en Flutter de una app web que ya existe y que está terminada.

**La app web es el modelo a copiar.** Está en la carpeta `referencia_web/` de este proyecto (HTML, CSS y JS). La versión Flutter debe verse y comportarse igual: mismas pantallas, mismos textos, mismos colores, mismos diálogos, misma validación y mismo manejo de errores. Si hay duda sobre cómo debe verse o funcionar algo, la respuesta está en `referencia_web/`.

- `referencia_web/js/api.js` → cómo se hacen las peticiones y cómo se maneja cada código de respuesta.
- `referencia_web/js/app.js` → pantallas, validaciones, textos de los mensajes y flujo de la app.
- `referencia_web/css/estilos.css` → colores exactos, bordes biselados, tamaños y estilo de cada elemento.
- `referencia_web/index.html` → estructura de cada ventana y sus campos.
- `referencia_web/img/` → íconos SVG que se deben reutilizar.

La documentación de la API está en `DOCUMENTACION_API.md`. **Lee la documentación y la app web completa antes de escribir código.**

**No modifiques nada dentro de `referencia_web/`.** Es solo para consultar.

---

## 1. Tecnología

- Flutter con Material, código en Dart.
- Debe correr en Chrome (`flutter run -d chrome`) y también verse bien en un celular Android.
- Paquetes permitidos (no agregar otros sin preguntarme):
  - `http` → peticiones a la API.
  - `shared_preferences` → guardar el token y los datos del usuario (equivale al `localStorage` de la web).
  - `google_fonts` → fuentes **Pixelify Sans** y **VT323**, las mismas de la web.
  - `flutter_svg` → para usar los íconos SVG de `referencia_web/img/`.
- Copia los SVG a `assets/img/` y decláralos en `pubspec.yaml`.
- Estructura sugerida:
  ```
  lib/
    main.dart
    servicios/api.dart          (todas las llamadas a la API, igual que api.js)
    servicios/sesion.dart       (guardar y leer token y usuario)
    tema/colores.dart           (paleta sacada de estilos.css)
    screens/login.dart
    screens/escritorio.dart
    screens/nueva_cotizacion.dart
    screens/mis_cotizaciones.dart
    screens/detalle_cotizacion.dart
    screens/editar_cotizacion.dart
    screens/perfil.dart
    screens/tarifas.dart
    screens/registro.dart
    widgets/ventana_retro.dart  (ventana con barra de título rosa)
    widgets/boton_retro.dart    (botón biselado 3D)
    widgets/campo_retro.dart    (input hundido)
    widgets/dialogo_retro.dart  (diálogos de error, éxito, aviso y confirmación)
    widgets/ticket_desglose.dart
    widgets/barra_tareas.dart
  ```

---

## 2. La API (igual que en la web)

- **URL base:** `https://api-paqueteria.onrender.com`, en una sola constante.
- Todo es JSON. Las respuestas traen `"ok": true` o `"ok": false`. En errores, el mensaje viene en `error` y a veces en `errors` (lista).
- Después del login se manda `Authorization: Bearer <token>` en cada petición protegida.
- **Servidor dormido en Render:** la primera petición puede tardar de 20 a 50 segundos. Al abrir la app se hace `GET /health` y mientras cualquier petición tarde se muestra la capa de carga con la barra de progreso de bloquecitos y el texto "Despertando al servidor...", igual que en la web.
- Se usan los mismos 12 endpoints que en la web (`/health`, login, perfil GET y PATCH, password PATCH, tarifas, simular, y listar, ver, crear, editar con PATCH y eliminar cotizaciones).
- **La app NO calcula costos.** Todo el desglose lo devuelve la API; la app solo lo muestra.

### Datos que se envían
- `largo`, `alto`, `ancho` → número mayor a 0, se mandan como `double`, no como texto.
- `tipo_envio` → `"Express"` o `"Basico"`.
- `region_envio` → `"Nacional"` o `"Internacional"`.
- `numero_paquetes` → `int` mayor o igual a 1.
- `referencia` → opcional, máximo 200 caracteres.
- Copia exactamente las mismas validaciones que tiene `app.js` (formulario de cotización, perfil y contraseña), con los mismos mensajes.

### Manejo de respuestas
Una sola función en `api.dart` hace la petición, agrega el token, guarda la entrada en el registro de peticiones e interpreta el código, igual que la función `peticion` de `api.js`:
- **400:** diálogo "Revisa los datos" con el `error` o la lista de `errors`.
- **401:** borrar sesión y regresar al login con el aviso "Tu sesión expiró". Excepciones: en el login muestra "Credenciales inválidas" y en el cambio de contraseña "La contraseña actual es incorrecta".
- **403:** "Acceso denegado".
- **404:** "La cotización no existe" y refrescar la lista.
- **500 o sin conexión:** "Algo salió mal, intenta más tarde".

---

## 3. Funcionalidades (todas las de la web)

- **Login:** ventanita "Te damos la bienvenida". Guarda el token y el usuario. Si ya hay token al abrir, entra directo. En cada login exitoso donde la contraseña sea igual al número de control, muestra el diálogo "Un consejito" para sugerir cambiarla.
- **Escritorio:** fondo rosa con patrón de corazoncitos, íconos para abrir cada ventana (Nueva cotización, Mis cotizaciones, Mi perfil, Tarifas, Registro), barra de tareas con botón Inicio, ventanas abiertas y reloj, y los stickers decorativos de la web.
- **Nueva cotización:** formulario con botón **Calcular** (simular) y **Guardar cotización**, más el ticket de desglose a un lado ("Vista previa" o "Cotización #id").
- **Mis cotizaciones:** tabla con ID, fecha, referencia, tipo, región, paquetes y total, con botones Ver, Editar y Eliminar. Mensaje bonito si está vacía.
- **Detalle**, **Editar** (manda solo lo que cambió con PATCH y muestra el nuevo total) y **Eliminar** con diálogo de confirmación propio.
- **Mi perfil:** pestañas de datos personales y cambio de contraseña, igual que en la web. `numero_control` es solo lectura.
- **Tarifas:** tarjetitas con cada tarifa, como en la web.
- **Registro de peticiones:** cada petición con hora, método, ruta, código, JSON enviado y JSON recibido. Contraseñas como `******` y token recortado.
- **Cerrar sesión** desde el menú Inicio, con confirmación.
- Dinero en formato `$982.52 MXN` y fechas legibles en español, igual que en la web.

---

## 4. Diseño: que se vea igual que la web 🌸

Estética Windows 95/98 + blogs de los 2000 en tonos rosas. Saca los colores, grosores de borde y tamaños de `estilos.css`.

- **Ventanas:** barra de título con degradado rosa (`LinearGradient`), ícono, título y botones de minimizar, maximizar y cerrar.
- **Bordes biselados:** con `Border` usando un color claro arriba e izquierda y uno oscuro abajo y derecha. Los botones se "hunden" al presionarlos (se invierten los colores del borde).
- **Inputs** hundidos, igual que en la web.
- **Diálogos** con los mismos íconos SVG de error, éxito, aviso y pregunta.
- **Escritorio en pantalla grande:** las ventanas van en un `Stack` y se pueden arrastrar desde la barra de título y traer al frente al tocarlas.
- **En celular:** cada ventana ocupa toda la pantalla, igual que en la web.
- Si el patrón de corazoncitos en SVG no se puede repetir fácil como fondo, dibújalo con `CustomPainter` para que quede igual.
- Si algo de la web no se puede hacer igual en Flutter (por ejemplo, el cursor de corazón), dímelo y propón la alternativa más parecida en lugar de quitarlo sin avisar.

---

## 5. Estilo de código

- Nombres de clases, funciones y variables sencillos y en español (`iniciarSesion`, `guardarCotizacion`, `VentanaRetro`).
- Usa `StatelessWidget` y `StatefulWidget` con `setState`. Nada de Provider, Riverpod, Bloc ni otros manejadores de estado.
- Acceso a los datos del JSON con corchetes: `datos['token']`, `cotizacion['total']`. Sin clases modelo complicadas.
- Poca abstracción: código directo y fácil de explicar en clase.
- Casi sin comentarios; solo cuando algo de verdad lo necesite.
- Cuando entregues cambios, dame los archivos completos.

---

## 6. Forma de trabajar

1. Lee `DOCUMENTACION_API.md` y toda la carpeta `referencia_web/`.
2. Si la carpeta todavía no es un proyecto de Flutter, créalo con `flutter create .` y agrega los paquetes.
3. Antes de escribir código, **propón un plan**: qué pantalla de la web corresponde a qué archivo de Flutter y en qué orden se construye. Espera mi visto bueno.
4. Construye por etapas, haz un commit al terminar cada una y avísame para probarla:
   1. Tema, widgets retro (ventana, botón, campo, diálogo), escritorio y login.
   2. Nueva cotización (calcular y guardar).
   3. Lista, detalle, editar y eliminar.
   4. Perfil y cambio de contraseña.
   5. Tarifas, registro de peticiones y detalles visuales.
5. Puedes probar la API con `curl`. Si necesitas credenciales, pídemelas en el momento. **Nunca escribas usuario, contraseña ni token en ningún archivo del proyecto.**
6. Al final, compara pantalla por pantalla contra la web y dime qué diferencias quedaron.
