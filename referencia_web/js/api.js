var URL_BASE = "https://api-paqueteria.onrender.com";

var registroPeticiones = [];

function recortarToken(token) {
  if (!token) {
    return token;
  }
  return token.substring(0, 6) + "...";
}

function ocultarDatosSensibles(valor) {
  if (valor === null || valor === undefined) {
    return valor;
  }
  if (Array.isArray(valor)) {
    return valor.map(ocultarDatosSensibles);
  }
  if (typeof valor !== "object") {
    return valor;
  }
  var copia = {};
  for (var clave in valor) {
    if (clave.toLowerCase().indexOf("password") !== -1) {
      copia[clave] = "******";
    } else if (clave === "token") {
      copia[clave] = recortarToken(valor[clave]);
    } else {
      copia[clave] = ocultarDatosSensibles(valor[clave]);
    }
  }
  return copia;
}

function agregarRegistro(entrada) {
  registroPeticiones.push(entrada);
  if (typeof dibujarRegistro === "function") {
    dibujarRegistro();
  }
}

function vaciarRegistro() {
  registroPeticiones = [];
  if (typeof dibujarRegistro === "function") {
    dibujarRegistro();
  }
}

function crearError(codigo, titulo, mensaje, errores, manejado) {
  return {
    "codigo": codigo,
    "titulo": titulo,
    "mensaje": mensaje,
    "errores": errores || [],
    "manejado": manejado === true
  };
}

async function peticion(metodo, ruta, cuerpo, opciones) {
  opciones = opciones || {};

  var encabezados = {};
  var token = localStorage.getItem("token");
  if (token && !opciones["sinToken"]) {
    encabezados["Authorization"] = "Bearer " + token;
  }

  var configuracion = { "method": metodo, "headers": encabezados };
  if (cuerpo !== undefined && cuerpo !== null) {
    encabezados["Content-Type"] = "application/json";
    configuracion["body"] = JSON.stringify(cuerpo);
  }

  var entrada = {
    "fecha": new Date(),
    "metodo": metodo,
    "ruta": ruta,
    "token": encabezados["Authorization"] ? "Bearer " + recortarToken(token) : null,
    "enviado": ocultarDatosSensibles(cuerpo),
    "codigo": null,
    "recibido": null
  };

  empezarCarga(opciones["textoCarga"]);

  var respuesta;
  try {
    respuesta = await fetch(URL_BASE + ruta, configuracion);
  } catch (errorRed) {
    terminarCarga();
    entrada["codigo"] = "Sin conexión";
    agregarRegistro(entrada);
    throw crearError(0, "Algo salió mal", "Algo salió mal, intenta más tarde.");
  }

  var datos = null;
  try {
    datos = await respuesta.json();
  } catch (errorJson) {
    datos = null;
  }
  terminarCarga();

  entrada["codigo"] = respuesta.status;
  entrada["recibido"] = ocultarDatosSensibles(datos);
  agregarRegistro(entrada);

  if (respuesta.ok) {
    return datos;
  }

  var codigo = respuesta.status;
  var mensajeApi = datos && datos["error"] ? datos["error"] : "";
  var errores = datos && Array.isArray(datos["errors"]) ? datos["errors"] : [];

  if (codigo === 400) {
    if (errores.length > 1) {
      throw crearError(400, "Revisa los datos", "Hay algunos detalles por corregir:", errores);
    }
    throw crearError(400, "Revisa los datos", mensajeApi || errores[0] || "Los datos enviados no son válidos.");
  }

  if (codigo === 401) {
    if (opciones["mensaje401"]) {
      throw crearError(401, "No se pudo continuar", opciones["mensaje401"]);
    }
    sesionExpirada();
    throw crearError(401, "Sesión expirada", "Tu sesión expiró", [], true);
  }

  if (codigo === 403) {
    throw crearError(403, "Acceso denegado", mensajeApi || "No tienes permiso para hacer esto.");
  }

  if (codigo === 404) {
    throw crearError(404, "No encontrada", opciones["mensaje404"] || "La cotización no existe.");
  }

  throw crearError(codigo, "Algo salió mal", "Algo salió mal, intenta más tarde.");
}

function verificarServidor() {
  return peticion("GET", "/health", null, {
    "sinToken": true,
    "textoCarga": "Despertando al servidor..."
  });
}

function simularCotizacion(datos) {
  return peticion("POST", "/api/cotizaciones/simular", datos);
}

function guardarCotizacionApi(datos) {
  return peticion("POST", "/api/cotizaciones", datos);
}

function listarCotizaciones() {
  return peticion("GET", "/api/cotizaciones");
}

function obtenerCotizacion(id) {
  return peticion("GET", "/api/cotizaciones/" + id);
}

function editarCotizacionApi(id, cambios) {
  return peticion("PATCH", "/api/cotizaciones/" + id, cambios);
}

function eliminarCotizacionApi(id) {
  return peticion("DELETE", "/api/cotizaciones/" + id);
}

var mensajeNoEncontrado = "No se encontró la información solicitada.";

function obtenerTarifas() {
  return peticion("GET", "/api/cotizaciones/tarifas", null, { "mensaje404": mensajeNoEncontrado });
}

function obtenerPerfil() {
  return peticion("GET", "/api/perfil", null, { "mensaje404": mensajeNoEncontrado });
}

function actualizarPerfilApi(cambios) {
  return peticion("PATCH", "/api/perfil", cambios, { "mensaje404": mensajeNoEncontrado });
}

function cambiarPasswordApi(actual, nueva) {
  return peticion("PATCH", "/api/perfil/password", {
    "password_actual": actual,
    "password_nueva": nueva
  }, {
    "mensaje401": "La contraseña actual es incorrecta.",
    "mensaje404": mensajeNoEncontrado
  });
}

function iniciarSesionApi(usuario, password) {
  return peticion("POST", "/api/auth/login", { "usuario": usuario, "password": password }, {
    "sinToken": true,
    "mensaje401": "Credenciales inválidas"
  });
}
