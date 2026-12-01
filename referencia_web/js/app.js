var zSiguiente = 10;
var contadorAperturas = 0;
var contadorCargas = 0;
var temporizadorCarga = null;
var temporizadorDespertar = null;
var arrastre = null;

var alAbrirVentana = {
  "lista": cargarCotizaciones,
  "perfil": cargarPerfil,
  "tarifas": cargarTarifas,
  "registro": dibujarRegistro
};

var iconosDialogo = {
  "error": "img/error.svg",
  "exito": "img/exito.svg",
  "aviso": "img/aviso.svg",
  "pregunta": "img/pregunta.svg"
};

/* ---------- Carga ---------- */

function empezarCarga(texto) {
  contadorCargas = contadorCargas + 1;
  if (contadorCargas > 1) {
    return;
  }
  var capa = document.getElementById("capa-carga");
  var parrafo = document.getElementById("texto-carga");

  if (texto) {
    parrafo.textContent = texto;
    capa.classList.remove("oculto");
    return;
  }

  parrafo.textContent = "Cargando...";
  temporizadorCarga = setTimeout(function () {
    capa.classList.remove("oculto");
  }, 400);
  temporizadorDespertar = setTimeout(function () {
    parrafo.textContent = "Despertando al servidor...";
  }, 5000);
}

function terminarCarga() {
  contadorCargas = contadorCargas - 1;
  if (contadorCargas > 0) {
    return;
  }
  contadorCargas = 0;
  clearTimeout(temporizadorCarga);
  clearTimeout(temporizadorDespertar);
  document.getElementById("capa-carga").classList.add("oculto");
}

/* ---------- Diálogos ---------- */

function mostrarDialogo(tipo, titulo, mensaje, botones, errores) {
  return new Promise(function (resolver) {
    var capa = document.createElement("div");
    capa.className = "capa";

    var ventana = document.createElement("div");
    ventana.className = "ventana ventana-dialogo";
    ventana.setAttribute("role", "alertdialog");
    ventana.setAttribute("aria-modal", "true");

    var barra = document.createElement("div");
    barra.className = "barra-titulo";
    var spanTitulo = document.createElement("span");
    spanTitulo.className = "titulo-ventana";
    spanTitulo.textContent = titulo;
    var cajaBotones = document.createElement("div");
    cajaBotones.className = "botones-titulo";
    var botonX = document.createElement("button");
    botonX.type = "button";
    botonX.setAttribute("aria-label", "Cerrar");
    botonX.innerHTML = "<span class=\"simbolo-cerrar\"></span>";
    cajaBotones.appendChild(botonX);
    barra.appendChild(spanTitulo);
    barra.appendChild(cajaBotones);

    var contenido = document.createElement("div");
    contenido.className = "contenido-dialogo";
    var icono = document.createElement("img");
    icono.src = iconosDialogo[tipo];
    icono.alt = "";
    var cajaMensaje = document.createElement("div");
    cajaMensaje.className = "mensaje-dialogo";
    var parrafo = document.createElement("p");
    parrafo.textContent = mensaje;
    cajaMensaje.appendChild(parrafo);

    if (errores && errores.length > 0) {
      var lista = document.createElement("ul");
      for (var i = 0; i < errores.length; i++) {
        var elemento = document.createElement("li");
        elemento.textContent = errores[i];
        lista.appendChild(elemento);
      }
      cajaMensaje.appendChild(lista);
    }
    contenido.appendChild(icono);
    contenido.appendChild(cajaMensaje);

    var fila = document.createElement("div");
    fila.className = "fila-botones";

    function cerrar(valor) {
      capa.remove();
      resolver(valor);
    }

    var primerBoton = null;
    botones.forEach(function (datosBoton) {
      var boton = document.createElement("button");
      boton.type = "button";
      boton.className = "boton";
      boton.textContent = datosBoton["texto"];
      boton.addEventListener("click", function () {
        cerrar(datosBoton["valor"]);
      });
      fila.appendChild(boton);
      if (!primerBoton) {
        primerBoton = boton;
        boton.classList.add("boton-principal");
      }
    });

    var valorCancelar = botones[botones.length - 1]["valor"];
    botonX.addEventListener("click", function () {
      cerrar(valorCancelar);
    });
    capa.addEventListener("keydown", function (evento) {
      if (evento.key === "Escape") {
        cerrar(valorCancelar);
      }
    });

    ventana.appendChild(barra);
    ventana.appendChild(contenido);
    ventana.appendChild(fila);
    capa.appendChild(ventana);
    document.body.appendChild(capa);
    primerBoton.focus();
  });
}

function mostrarError(titulo, mensaje, errores) {
  return mostrarDialogo("error", titulo, mensaje, [{ "texto": "Aceptar", "valor": true }], errores);
}

function mostrarExito(mensaje) {
  return mostrarDialogo("exito", "¡Listo!", mensaje, [{ "texto": "Aceptar", "valor": true }]);
}

function mostrarAviso(titulo, mensaje) {
  return mostrarDialogo("aviso", titulo, mensaje, [{ "texto": "Aceptar", "valor": true }]);
}

function pedirConfirmacion(titulo, mensaje, textoSi) {
  return mostrarDialogo("pregunta", titulo, mensaje, [
    { "texto": textoSi || "Aceptar", "valor": true },
    { "texto": "Cancelar", "valor": false }
  ]);
}

function mostrarErrorApi(error) {
  if (error["manejado"]) {
    return;
  }
  return mostrarError(error["titulo"], error["mensaje"], error["errores"]);
}

/* ---------- Ventanas ---------- */

function esPantallaChica() {
  return window.matchMedia("(max-width: 700px)").matches;
}

function obtenerVentana(nombre) {
  return document.querySelector(".ventana[data-ventana=\"" + nombre + "\"]");
}

function prepararVentanas() {
  var ventanas = document.querySelectorAll(".ventana[data-ventana]");
  ventanas.forEach(function (ventana) {
    var barra = ventana.querySelector(".barra-titulo");

    ventana.querySelector("[data-accion=\"minimizar\"]").addEventListener("click", function () {
      minimizarVentana(ventana);
    });
    ventana.querySelector("[data-accion=\"maximizar\"]").addEventListener("click", function () {
      alternarMaximizar(ventana);
    });
    ventana.querySelector("[data-accion=\"cerrar\"]").addEventListener("click", function () {
      cerrarVentana(ventana);
    });
    ventana.addEventListener("pointerdown", function () {
      traerAlFrente(ventana);
    });

    hacerArrastrable(ventana, barra);
  });
}

function abrirVentana(nombre) {
  var ventana = obtenerVentana(nombre);
  if (!ventana) {
    return;
  }
  if (!ventana.classList.contains("abierta")) {
    ventana.classList.add("abierta");
    posicionarVentana(ventana);
    agregarBotonTarea(ventana);
    if (alAbrirVentana[nombre]) {
      alAbrirVentana[nombre]();
    }
  }
  ventana.classList.remove("minimizada");
  traerAlFrente(ventana);
}

function ventanaAbierta(nombre) {
  return obtenerVentana(nombre).classList.contains("abierta");
}

function cambiarTituloVentana(nombre, titulo) {
  var ventana = obtenerVentana(nombre);
  ventana.setAttribute("data-titulo", titulo);
  ventana.querySelector("[data-texto-titulo]").textContent = titulo;
  var boton = document.querySelector("[data-tarea=\"" + nombre + "\"]");
  if (boton) {
    boton.title = titulo;
    boton.querySelector("span").textContent = titulo;
  }
}

function posicionarVentana(ventana) {
  if (esPantallaChica()) {
    return;
  }
  var area = document.getElementById("area-ventanas");
  var paso = (contadorAperturas % 6) * 28;
  contadorAperturas = contadorAperturas + 1;

  var x = Math.round((area.clientWidth - ventana.offsetWidth) / 2) - 70 + paso;
  var y = 30 + paso;
  x = Math.max(8, Math.min(x, area.clientWidth - ventana.offsetWidth - 8));
  y = Math.max(8, Math.min(y, area.clientHeight - ventana.offsetHeight - 8));

  ventana.style.left = x + "px";
  ventana.style.top = y + "px";
}

function cerrarVentana(ventana) {
  ventana.classList.remove("abierta", "minimizada", "maximizada", "activa");
  quitarBotonTarea(ventana.getAttribute("data-ventana"));
  activarVentanaSuperior();
}

function minimizarVentana(ventana) {
  ventana.classList.add("minimizada");
  activarVentanaSuperior();
}

function alternarMaximizar(ventana) {
  if (esPantallaChica()) {
    return;
  }
  ventana.classList.toggle("maximizada");
}

function cerrarTodasLasVentanas() {
  document.querySelectorAll(".ventana[data-ventana]").forEach(function (ventana) {
    ventana.classList.remove("abierta", "minimizada", "maximizada", "activa");
  });
  document.getElementById("tareas").innerHTML = "";
}

function traerAlFrente(ventana) {
  zSiguiente = zSiguiente + 1;
  ventana.style.zIndex = zSiguiente;
  marcarActiva(ventana);
}

function activarVentanaSuperior() {
  var mejor = null;
  document.querySelectorAll(".ventana.abierta:not(.minimizada)").forEach(function (ventana) {
    if (!mejor || Number(ventana.style.zIndex) > Number(mejor.style.zIndex)) {
      mejor = ventana;
    }
  });
  marcarActiva(mejor);
}

function marcarActiva(ventanaActiva) {
  document.querySelectorAll(".ventana[data-ventana]").forEach(function (ventana) {
    var esActiva = ventana === ventanaActiva;
    ventana.classList.toggle("activa", esActiva);
    ventana.classList.toggle("inactiva", !esActiva);
  });
  document.querySelectorAll(".boton-tarea").forEach(function (boton) {
    var nombre = ventanaActiva ? ventanaActiva.getAttribute("data-ventana") : "";
    boton.classList.toggle("presionado", boton.getAttribute("data-tarea") === nombre);
  });
}

function hacerArrastrable(ventana, barra) {
  barra.addEventListener("pointerdown", function (evento) {
    if (evento.target.closest("button")) {
      return;
    }
    if (ventana.classList.contains("maximizada") || esPantallaChica()) {
      return;
    }
    arrastre = {
      "ventana": ventana,
      "x": evento.clientX - ventana.offsetLeft,
      "y": evento.clientY - ventana.offsetTop
    };
    barra.setPointerCapture(evento.pointerId);
  });

  barra.addEventListener("pointermove", function (evento) {
    if (!arrastre || arrastre["ventana"] !== ventana) {
      return;
    }
    var area = document.getElementById("area-ventanas");
    var x = evento.clientX - arrastre["x"];
    var y = evento.clientY - arrastre["y"];
    x = Math.min(Math.max(x, 80 - ventana.offsetWidth), area.clientWidth - 80);
    y = Math.min(Math.max(y, 0), area.clientHeight - 32);
    ventana.style.left = x + "px";
    ventana.style.top = y + "px";
  });

  barra.addEventListener("pointerup", function () {
    arrastre = null;
  });

  barra.addEventListener("dblclick", function (evento) {
    if (!evento.target.closest("button")) {
      alternarMaximizar(ventana);
    }
  });
}

/* ---------- Barra de tareas ---------- */

function agregarBotonTarea(ventana) {
  var nombre = ventana.getAttribute("data-ventana");
  var boton = document.createElement("button");
  boton.type = "button";
  boton.className = "boton boton-tarea";
  boton.setAttribute("data-tarea", nombre);
  boton.title = ventana.getAttribute("data-titulo");

  var icono = document.createElement("img");
  icono.src = ventana.getAttribute("data-icono");
  icono.alt = "";
  var texto = document.createElement("span");
  texto.textContent = ventana.getAttribute("data-titulo");
  boton.appendChild(icono);
  boton.appendChild(texto);

  boton.addEventListener("click", function () {
    var estaAlFrente = ventana.classList.contains("activa") && !ventana.classList.contains("minimizada");
    if (estaAlFrente) {
      minimizarVentana(ventana);
    } else {
      abrirVentana(nombre);
    }
  });

  document.getElementById("tareas").appendChild(boton);
}

function quitarBotonTarea(nombre) {
  var boton = document.querySelector("[data-tarea=\"" + nombre + "\"]");
  if (boton) {
    boton.remove();
  }
}

function actualizarReloj() {
  var ahora = new Date();
  var reloj = document.getElementById("reloj");
  reloj.textContent = ahora.toLocaleTimeString("es-MX", { "hour": "2-digit", "minute": "2-digit" });
  reloj.title = ahora.toLocaleDateString("es-MX", {
    "weekday": "long",
    "day": "numeric",
    "month": "long",
    "year": "numeric"
  });
}

function alternarMenuInicio() {
  document.getElementById("menu-inicio").classList.toggle("oculto");
  document.getElementById("boton-inicio").classList.toggle("presionado");
}

function cerrarMenuInicio() {
  document.getElementById("menu-inicio").classList.add("oculto");
  document.getElementById("boton-inicio").classList.remove("presionado");
}

/* ---------- Formato ---------- */

function escaparHTML(texto) {
  return String(texto)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

function formatearDinero(valor) {
  return "$" + Number(valor).toLocaleString("es-MX", {
    "minimumFractionDigits": 2,
    "maximumFractionDigits": 2
  }) + " MXN";
}

function formatearNumero(valor) {
  return Number(valor).toLocaleString("es-MX", { "maximumFractionDigits": 3 });
}

function convertirFecha(texto) {
  if (!texto) {
    return null;
  }
  var fecha = new Date(String(texto).replace(" ", "T") + "Z");
  if (isNaN(fecha.getTime())) {
    return null;
  }
  return fecha;
}

function formatearFecha(texto) {
  var fecha = convertirFecha(texto);
  if (!fecha) {
    return texto || "";
  }
  return fecha.toLocaleString("es-MX", {
    "day": "numeric",
    "month": "long",
    "year": "numeric",
    "hour": "2-digit",
    "minute": "2-digit"
  });
}

function formatearFechaCorta(texto) {
  var fecha = convertirFecha(texto);
  if (!fecha) {
    return texto || "";
  }
  return fecha.toLocaleString("es-MX", {
    "day": "numeric",
    "month": "short",
    "year": "numeric",
    "hour": "2-digit",
    "minute": "2-digit"
  });
}

function normalizarTipo(tipo) {
  var texto = String(tipo || "").toLowerCase();
  if (texto === "basico" || texto === "básico") {
    return "Basico";
  }
  if (texto === "express") {
    return "Express";
  }
  return tipo;
}

function nombreTipoEnvio(tipo) {
  return normalizarTipo(tipo) === "Basico" ? "Básico" : tipo;
}

function ponerEstado(nombreVentana, texto) {
  document.getElementById("estado-" + nombreVentana).textContent = texto;
}

/* ---------- Cotizaciones: formulario y desglose ---------- */

var nombresCampos = {
  "largo": "El largo",
  "alto": "El alto",
  "ancho": "El ancho"
};

function leerFormularioCotizacion(form) {
  var errores = [];
  var invalidos = [];

  ["largo", "alto", "ancho"].forEach(function (campo) {
    var texto = form.elements[campo].value.trim();
    var numero = Number(texto);
    if (texto === "" || !isFinite(numero) || numero <= 0) {
      errores.push(nombresCampos[campo] + " debe ser un número mayor a 0.");
      invalidos.push(campo);
    }
  });

  var tipo = form.elements["tipo_envio"].value;
  if (tipo !== "Express" && tipo !== "Basico") {
    errores.push("Elige un tipo de envío: Express o Básico.");
    invalidos.push("tipo_envio");
  }

  var region = form.elements["region_envio"].value;
  if (region !== "Nacional" && region !== "Internacional") {
    errores.push("Elige una región: Nacional o Internacional.");
    invalidos.push("region_envio");
  }

  var textoPaquetes = form.elements["numero_paquetes"].value.trim();
  var paquetes = Number(textoPaquetes);
  if (textoPaquetes === "" || !Number.isInteger(paquetes) || paquetes < 1) {
    errores.push("El número de paquetes debe ser un entero mayor o igual a 1.");
    invalidos.push("numero_paquetes");
  }

  var referencia = form.elements["referencia"].value.trim();
  if (referencia.length > 200) {
    errores.push("La referencia puede tener máximo 200 caracteres.");
    invalidos.push("referencia");
  }

  var datos = {
    "largo": Number(form.elements["largo"].value),
    "alto": Number(form.elements["alto"].value),
    "ancho": Number(form.elements["ancho"].value),
    "tipo_envio": tipo,
    "region_envio": region,
    "numero_paquetes": parseInt(textoPaquetes, 10)
  };
  if (referencia !== "") {
    datos["referencia"] = referencia;
  }

  return { "datos": datos, "errores": errores, "invalidos": invalidos };
}

function mostrarErroresFormulario(form, lectura) {
  var aviso = form.querySelector("[data-aviso]");
  form.querySelectorAll(".campo-invalido").forEach(function (campo) {
    campo.classList.remove("campo-invalido");
  });
  aviso.innerHTML = "";

  if (lectura["errores"].length === 0) {
    return true;
  }

  lectura["invalidos"].forEach(function (nombre) {
    form.elements[nombre].classList.add("campo-invalido");
  });
  var html = "<ul>";
  lectura["errores"].forEach(function (error) {
    html = html + "<li>" + escaparHTML(error) + "</li>";
  });
  aviso.innerHTML = html + "</ul>";
  form.elements[lectura["invalidos"][0]].focus();
  return false;
}

function filaDesglose(etiqueta, valor, clase) {
  var atributo = clase ? " class=\"" + clase + "\"" : "";
  return "<tr" + atributo + "><th scope=\"row\">" + etiqueta + "</th><td>" + valor + "</td></tr>";
}

function crearDesglose(cotizacion, titulo) {
  var paquetes = cotizacion["numero_paquetes"];
  var html = "<div class=\"ticket\">";
  html = html + "<h2 class=\"ticket-encabezado\">♥ " + escaparHTML(titulo) + " ♥</h2>";
  html = html + "<p class=\"ticket-resumen\">" +
    formatearNumero(cotizacion["largo"]) + " × " +
    formatearNumero(cotizacion["alto"]) + " × " +
    formatearNumero(cotizacion["ancho"]) + " cm · " +
    paquetes + (paquetes === 1 ? " paquete" : " paquetes") + "<br>" +
    escaparHTML(nombreTipoEnvio(cotizacion["tipo_envio"])) + " · " +
    escaparHTML(cotizacion["region_envio"]) + "</p>";

  if (cotizacion["referencia"]) {
    html = html + "<p class=\"ticket-referencia\">“" + escaparHTML(cotizacion["referencia"]) + "”</p>";
  }

  html = html + "<table class=\"tabla-desglose\"><tbody>";
  html = html + filaDesglose("Peso volumétrico unitario", formatearNumero(cotizacion["peso_volumetrico_unitario"]) + " kg");
  html = html + filaDesglose("Peso volumétrico total", formatearNumero(cotizacion["peso_volumetrico_total"]) + " kg");
  html = html + filaDesglose("Peso cobrable", formatearNumero(cotizacion["peso_cobrable_kg"]) + " kg");
  html = html + filaDesglose("Costo base", formatearDinero(cotizacion["costo_base"]), "fila-separada");
  html = html + filaDesglose("Costo por peso", formatearDinero(cotizacion["costo_peso_volumetrico"]));
  html = html + filaDesglose("Extra por tipo de envío", formatearDinero(cotizacion["costo_extra_envio"]));
  html = html + filaDesglose("Extra por región", formatearDinero(cotizacion["costo_extra_region"]));
  html = html + filaDesglose("Subtotal", formatearDinero(cotizacion["subtotal"]), "fila-separada");
  html = html + filaDesglose("IVA", formatearDinero(cotizacion["iva"]));
  html = html + "</tbody><tfoot>";
  html = html + filaDesglose("Total", formatearDinero(cotizacion["total"]), "fila-total");
  html = html + "</tfoot></table>";

  if (cotizacion["created_at"]) {
    html = html + "<p class=\"ticket-fecha\">Creada el " + escaparHTML(formatearFecha(cotizacion["created_at"])) + "</p>";
  }
  return html + "</div>";
}

function mostrarResultadoVacio(idContenedor) {
  document.getElementById(idContenedor).innerHTML =
    "<div class=\"resultado-vacio\"><img src=\"img/paquete.svg\" alt=\"\"><p>Aún no hay cálculo</p></div>";
}

function mostrarDesglose(idContenedor, cotizacion, titulo) {
  var contenedor = document.getElementById(idContenedor);
  contenedor.innerHTML = crearDesglose(cotizacion, titulo);
  if (esPantallaChica()) {
    contenedor.scrollIntoView({ "behavior": "smooth", "block": "start" });
  }
}

/* ---------- Nueva cotización ---------- */

var resultadoNuevaEsVistaPrevia = false;

function bloquearBotonesNueva(bloquear) {
  document.getElementById("boton-calcular").disabled = bloquear;
  document.getElementById("boton-guardar").disabled = bloquear;
}

async function calcularCotizacion() {
  var form = document.getElementById("form-nueva");
  var lectura = leerFormularioCotizacion(form);
  if (!mostrarErroresFormulario(form, lectura)) {
    return;
  }

  bloquearBotonesNueva(true);
  try {
    var respuesta = await simularCotizacion(lectura["datos"]);
    mostrarDesglose("resultado-nueva", respuesta["simulacion"], "Vista previa");
    resultadoNuevaEsVistaPrevia = true;
    ponerEstado("nueva", respuesta["message"] || "Cálculo listo. Todavía no se ha guardado.");
  } catch (error) {
    mostrarErrorApi(error);
  } finally {
    bloquearBotonesNueva(false);
  }
}

async function guardarCotizacion(evento) {
  evento.preventDefault();
  var form = document.getElementById("form-nueva");
  var lectura = leerFormularioCotizacion(form);
  if (!mostrarErroresFormulario(form, lectura)) {
    return;
  }

  bloquearBotonesNueva(true);
  try {
    var respuesta = await guardarCotizacionApi(lectura["datos"]);
    var cotizacion = respuesta["cotizacion"];
    mostrarDesglose("resultado-nueva", cotizacion, "Cotización #" + cotizacion["id"]);
    resultadoNuevaEsVistaPrevia = false;
    form.reset();
    ponerEstado("nueva", respuesta["message"]);
    mostrarExito(respuesta["message"]);
    refrescarListaSiAbierta();
  } catch (error) {
    mostrarErrorApi(error);
  } finally {
    bloquearBotonesNueva(false);
  }
}

function alCambiarFormularioNueva(evento) {
  evento.target.classList.remove("campo-invalido");
  if (resultadoNuevaEsVistaPrevia) {
    resultadoNuevaEsVistaPrevia = false;
    mostrarResultadoVacio("resultado-nueva");
    ponerEstado("nueva", "Listo");
  }
}

/* ---------- Mis cotizaciones ---------- */

var cotizacionDetalle = null;
var cotizacionEditando = null;

function refrescarListaSiAbierta() {
  if (ventanaAbierta("lista")) {
    cargarCotizaciones();
  }
}

async function cargarCotizaciones() {
  ponerEstado("lista", "Cargando...");
  try {
    var respuesta = await listarCotizaciones();
    var cotizaciones = respuesta["cotizaciones"] || [];
    dibujarTabla(cotizaciones);
    var total = respuesta["total_registros"];
    if (total === undefined) {
      total = cotizaciones.length;
    }
    ponerEstado("lista", total === 1 ? "1 cotización" : total + " cotizaciones");
  } catch (error) {
    ponerEstado("lista", "No se pudo cargar la lista");
    mostrarErrorApi(error);
  }
}

function dibujarTabla(cotizaciones) {
  var vacia = cotizaciones.length === 0;
  document.getElementById("contenedor-tabla").classList.toggle("oculto", vacia);
  document.getElementById("lista-vacia").classList.toggle("oculto", !vacia);

  var ordenadas = cotizaciones.slice().sort(function (a, b) {
    return b["id"] - a["id"];
  });

  var html = "";
  ordenadas.forEach(function (cotizacion) {
    var id = Number(cotizacion["id"]);
    var referencia = cotizacion["referencia"]
      ? escaparHTML(cotizacion["referencia"])
      : "<span class=\"sin-dato\">—</span>";

    html = html + "<tr>" +
      "<td data-etiqueta=\"ID\">#" + id + "</td>" +
      "<td data-etiqueta=\"Fecha\">" + escaparHTML(formatearFechaCorta(cotizacion["created_at"])) + "</td>" +
      "<td data-etiqueta=\"Referencia\" class=\"celda-referencia\" title=\"" + escaparHTML(cotizacion["referencia"] || "") + "\">" + referencia + "</td>" +
      "<td data-etiqueta=\"Tipo\">" + escaparHTML(nombreTipoEnvio(cotizacion["tipo_envio"])) + "</td>" +
      "<td data-etiqueta=\"Región\">" + escaparHTML(cotizacion["region_envio"]) + "</td>" +
      "<td data-etiqueta=\"Paquetes\" class=\"celda-numero\">" + escaparHTML(cotizacion["numero_paquetes"]) + "</td>" +
      "<td data-etiqueta=\"Total\" class=\"celda-numero celda-total\">" + formatearDinero(cotizacion["total"]) + "</td>" +
      "<td class=\"celda-acciones\"><div class=\"acciones\">" +
      "<button type=\"button\" class=\"boton boton-chico\" data-ver=\"" + id + "\">Ver</button>" +
      "<button type=\"button\" class=\"boton boton-chico\" data-editar=\"" + id + "\">Editar</button>" +
      "<button type=\"button\" class=\"boton boton-chico\" data-eliminar=\"" + id + "\">Eliminar</button>" +
      "</div></td>" +
      "</tr>";
  });
  document.getElementById("cuerpo-tabla").innerHTML = html;
}

function alClicEnTabla(evento) {
  var boton = evento.target.closest("button");
  if (!boton) {
    return;
  }
  if (boton.hasAttribute("data-ver")) {
    verCotizacion(boton.getAttribute("data-ver"));
  } else if (boton.hasAttribute("data-editar")) {
    abrirEdicion(boton.getAttribute("data-editar"));
  } else if (boton.hasAttribute("data-eliminar")) {
    eliminarCotizacion(boton.getAttribute("data-eliminar"));
  }
}

function cerrarVentanasDeCotizacion(id) {
  if (cotizacionDetalle && String(cotizacionDetalle["id"]) === String(id) && ventanaAbierta("detalle")) {
    cerrarVentana(obtenerVentana("detalle"));
  }
  if (cotizacionEditando && String(cotizacionEditando["id"]) === String(id) && ventanaAbierta("editar")) {
    cerrarVentana(obtenerVentana("editar"));
  }
}

function manejarErrorCotizacion(error, id) {
  mostrarErrorApi(error);
  if (error["codigo"] === 404) {
    cerrarVentanasDeCotizacion(id);
    refrescarListaSiAbierta();
  }
}

function mostrarDetalle(cotizacion) {
  cotizacionDetalle = cotizacion;
  document.getElementById("contenido-detalle").innerHTML =
    crearDesglose(cotizacion, "Cotización #" + cotizacion["id"]);
  cambiarTituloVentana("detalle", "Cotización #" + cotizacion["id"]);
}

async function verCotizacion(id) {
  try {
    var respuesta = await obtenerCotizacion(id);
    mostrarDetalle(respuesta["cotizacion"]);
    abrirVentana("detalle");
  } catch (error) {
    manejarErrorCotizacion(error, id);
  }
}

function llenarFormularioEdicion(cotizacion) {
  var form = document.getElementById("form-editar");
  form.elements["largo"].value = cotizacion["largo"];
  form.elements["alto"].value = cotizacion["alto"];
  form.elements["ancho"].value = cotizacion["ancho"];
  form.elements["tipo_envio"].value = normalizarTipo(cotizacion["tipo_envio"]);
  form.elements["region_envio"].value = cotizacion["region_envio"];
  form.elements["numero_paquetes"].value = cotizacion["numero_paquetes"];
  form.elements["referencia"].value = cotizacion["referencia"] || "";
  mostrarErroresFormulario(form, { "errores": [], "invalidos": [] });
}

async function abrirEdicion(id) {
  try {
    var respuesta = await obtenerCotizacion(id);
    cotizacionEditando = respuesta["cotizacion"];
    llenarFormularioEdicion(cotizacionEditando);
    document.getElementById("resultado-editar").innerHTML =
      crearDesglose(cotizacionEditando, "Antes de editar");
    cambiarTituloVentana("editar", "Editar cotización #" + cotizacionEditando["id"]);
    ponerEstado("editar", "Listo");
    abrirVentana("editar");
  } catch (error) {
    manejarErrorCotizacion(error, id);
  }
}

function obtenerCambios(original, datos, referenciaNueva) {
  var cambios = {};
  ["largo", "alto", "ancho", "numero_paquetes"].forEach(function (campo) {
    if (Number(original[campo]) !== datos[campo]) {
      cambios[campo] = datos[campo];
    }
  });
  if (normalizarTipo(original["tipo_envio"]) !== datos["tipo_envio"]) {
    cambios["tipo_envio"] = datos["tipo_envio"];
  }
  if (original["region_envio"] !== datos["region_envio"]) {
    cambios["region_envio"] = datos["region_envio"];
  }
  if ((original["referencia"] || "") !== referenciaNueva) {
    cambios["referencia"] = referenciaNueva;
  }
  return cambios;
}

function bloquearBotonesEdicion(bloquear) {
  document.getElementById("editar-guardar").disabled = bloquear;
  document.getElementById("editar-cancelar").disabled = bloquear;
}

async function guardarEdicion(evento) {
  evento.preventDefault();
  var form = document.getElementById("form-editar");
  var lectura = leerFormularioCotizacion(form);
  if (!mostrarErroresFormulario(form, lectura)) {
    return;
  }

  var id = cotizacionEditando["id"];
  var referenciaNueva = form.elements["referencia"].value.trim();
  var cambios = obtenerCambios(cotizacionEditando, lectura["datos"], referenciaNueva);
  if (Object.keys(cambios).length === 0) {
    form.querySelector("[data-aviso]").textContent = "No cambiaste ningún dato.";
    return;
  }

  bloquearBotonesEdicion(true);
  try {
    var respuesta = await editarCotizacionApi(id, cambios);
    cotizacionEditando = respuesta["cotizacion"];
    llenarFormularioEdicion(cotizacionEditando);
    mostrarDesglose("resultado-editar", cotizacionEditando, "Cotización #" + id + " actualizada");
    ponerEstado("editar", respuesta["message"]);
    if (cotizacionDetalle && String(cotizacionDetalle["id"]) === String(id)) {
      mostrarDetalle(cotizacionEditando);
    }
    refrescarListaSiAbierta();
    mostrarExito(respuesta["message"] + " Nuevo total: " + formatearDinero(cotizacionEditando["total"]));
  } catch (error) {
    manejarErrorCotizacion(error, id);
  } finally {
    bloquearBotonesEdicion(false);
  }
}

async function eliminarCotizacion(id) {
  var confirmar = await pedirConfirmacion(
    "Eliminar cotización",
    "¿Seguro que quieres eliminar la cotización #" + id + "? Esta acción no se puede deshacer.",
    "Eliminar"
  );
  if (!confirmar) {
    return;
  }
  try {
    var respuesta = await eliminarCotizacionApi(id);
    cerrarVentanasDeCotizacion(id);
    refrescarListaSiAbierta();
    mostrarExito(respuesta["message"]);
  } catch (error) {
    manejarErrorCotizacion(error, id);
  }
}

/* ---------- Mi perfil ---------- */

var perfilActual = null;

var camposPerfil = ["nombre_completo", "email", "telefono", "direccion", "ciudad", "estado", "codigo_postal"];

function mostrarPestana(nombre) {
  document.querySelectorAll(".pestana").forEach(function (pestana) {
    var activa = pestana.getAttribute("data-pestana") === nombre;
    pestana.classList.toggle("activa", activa);
    pestana.setAttribute("aria-selected", activa ? "true" : "false");
  });
  document.querySelectorAll(".panel-pestana").forEach(function (panel) {
    panel.classList.toggle("oculto", panel.getAttribute("data-panel") !== nombre);
  });
}

async function cargarPerfil() {
  ponerEstado("perfil", "Cargando...");
  try {
    var respuesta = await obtenerPerfil();
    mostrarPerfil(respuesta["user"]);
    ponerEstado("perfil", "Listo");
  } catch (error) {
    ponerEstado("perfil", "No se pudo cargar el perfil");
    mostrarErrorApi(error);
  }
}

function mostrarPerfil(usuario) {
  perfilActual = usuario;
  var form = document.getElementById("form-perfil");
  document.getElementById("perfil-numero").value = usuario["numero_control"];
  camposPerfil.forEach(function (campo) {
    form.elements[campo].value = usuario[campo] || "";
  });
  mostrarErroresFormulario(form, { "errores": [], "invalidos": [] });
  localStorage.setItem("usuario", JSON.stringify(usuario));
  actualizarNombreMenu();
}

function esCorreoValido(correo) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo);
}

async function guardarPerfil(evento) {
  evento.preventDefault();
  var form = document.getElementById("form-perfil");
  if (!perfilActual) {
    return;
  }

  var cambios = {};
  camposPerfil.forEach(function (campo) {
    var valor = form.elements[campo].value.trim();
    if (valor !== (perfilActual[campo] || "")) {
      cambios[campo] = valor;
    }
  });

  var errores = [];
  var invalidos = [];
  var soloLetras = /^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ .'-]+$/;

  if (cambios["nombre_completo"] !== undefined) {
    if (cambios["nombre_completo"] === "") {
      errores.push("El nombre completo no puede quedar vacío.");
      invalidos.push("nombre_completo");
    } else if (!soloLetras.test(cambios["nombre_completo"]) || cambios["nombre_completo"].length < 3) {
      errores.push("El nombre solo puede tener letras y espacios (mínimo 3).");
      invalidos.push("nombre_completo");
    }
  }
  if (cambios["email"] && !esCorreoValido(cambios["email"])) {
    errores.push("Escribe un correo válido, por ejemplo nombre@correo.com.");
    invalidos.push("email");
  }
  if (cambios["telefono"] && !/^\d{10}$/.test(cambios["telefono"])) {
    errores.push("El teléfono debe tener 10 dígitos, solo números.");
    invalidos.push("telefono");
  }
  if (cambios["direccion"] && cambios["direccion"].length > 150) {
    errores.push("La dirección puede tener máximo 150 caracteres.");
    invalidos.push("direccion");
  }
  if (cambios["ciudad"] && !soloLetras.test(cambios["ciudad"])) {
    errores.push("La ciudad solo puede tener letras y espacios.");
    invalidos.push("ciudad");
  }
  if (cambios["estado"] && !soloLetras.test(cambios["estado"])) {
    errores.push("El estado solo puede tener letras y espacios.");
    invalidos.push("estado");
  }
  if (cambios["codigo_postal"] && !/^\d{5}$/.test(cambios["codigo_postal"])) {
    errores.push("El código postal debe tener 5 dígitos.");
    invalidos.push("codigo_postal");
  }
  if (!mostrarErroresFormulario(form, { "errores": errores, "invalidos": invalidos })) {
    return;
  }
  if (Object.keys(cambios).length === 0) {
    form.querySelector("[data-aviso]").textContent = "No cambiaste ningún dato.";
    return;
  }

  var boton = document.getElementById("perfil-guardar");
  boton.disabled = true;
  try {
    var respuesta = await actualizarPerfilApi(cambios);
    mostrarPerfil(respuesta["user"] || Object.assign({}, perfilActual, cambios));
    ponerEstado("perfil", respuesta["message"]);
    mostrarExito(respuesta["message"]);
  } catch (error) {
    mostrarErrorApi(error);
  } finally {
    boton.disabled = false;
  }
}

function deshacerPerfil() {
  if (perfilActual) {
    mostrarPerfil(perfilActual);
    ponerEstado("perfil", "Listo");
  }
}

async function cambiarPassword(evento) {
  evento.preventDefault();
  var form = document.getElementById("form-password");
  var actual = form.elements["password_actual"].value;
  var nueva = form.elements["password_nueva"].value;
  var confirmacion = form.elements["password_confirmar"].value;

  var errores = [];
  var invalidos = [];
  if (actual === "") {
    errores.push("Escribe tu contraseña actual.");
    invalidos.push("password_actual");
  }
  var usuario = obtenerUsuarioGuardado();
  var numeroControl = usuario ? String(usuario["numero_control"]) : "";
  if (nueva.length < 6) {
    errores.push("La contraseña nueva debe tener al menos 6 caracteres.");
    invalidos.push("password_nueva");
  } else if (actual !== "" && nueva === actual) {
    errores.push("La contraseña nueva debe ser diferente a la actual.");
    invalidos.push("password_nueva");
  } else if (nueva === numeroControl) {
    errores.push("La contraseña nueva no puede ser tu número de control.");
    invalidos.push("password_nueva");
  }
  if (nueva !== confirmacion) {
    errores.push("La confirmación no coincide con la contraseña nueva.");
    invalidos.push("password_confirmar");
  }
  if (!mostrarErroresFormulario(form, { "errores": errores, "invalidos": invalidos })) {
    return;
  }

  var boton = document.getElementById("password-guardar");
  boton.disabled = true;
  try {
    var respuesta = await cambiarPasswordApi(actual, nueva);
    form.reset();
    ponerEstado("perfil", respuesta["message"]);
    mostrarExito(respuesta["message"]);
  } catch (error) {
    mostrarErrorApi(error);
  } finally {
    boton.disabled = false;
  }
}

/* ---------- Tarifas ---------- */

var etiquetasTarifas = {
  "costo_base_servicio": { "nombre": "Costo base del servicio", "tipo": "dinero" },
  "costo_por_kg_volumetrico": { "nombre": "Costo por kg volumétrico", "tipo": "dinero-kg" },
  "costo_extra_express": { "nombre": "Extra por envío Express", "tipo": "dinero" },
  "costo_extra_internacional": { "nombre": "Extra por envío Internacional", "tipo": "dinero" },
  "iva_porcentaje": { "nombre": "IVA", "tipo": "porcentaje" },
  "factor_volumetrico": { "nombre": "Factor volumétrico", "tipo": "factor" }
};

function formatearTarifa(valor, tipo) {
  if (tipo === "dinero") {
    return formatearDinero(valor);
  }
  if (tipo === "dinero-kg") {
    return formatearDinero(valor) + " / kg";
  }
  if (tipo === "porcentaje") {
    return formatearNumero(valor) + "%";
  }
  if (tipo === "factor") {
    return "÷ " + formatearNumero(valor);
  }
  if (typeof valor === "number") {
    return formatearNumero(valor);
  }
  return escaparHTML(typeof valor === "object" ? JSON.stringify(valor) : valor);
}

function nombreLegible(clave) {
  var texto = String(clave).replace(/_/g, " ");
  return texto.charAt(0).toUpperCase() + texto.slice(1);
}

function dibujarTarifas(tarifas) {
  var contenedor = document.getElementById("contenido-tarifas");
  if (!tarifas || typeof tarifas !== "object") {
    contenedor.innerHTML = "<pre class=\"bloque-registro\">" + escaparHTML(JSON.stringify(tarifas, null, 2)) + "</pre>";
    return;
  }

  var html = "";
  Object.keys(tarifas).forEach(function (clave) {
    var datos = etiquetasTarifas[clave];
    var nombre = datos ? datos["nombre"] : nombreLegible(clave);
    var tipo = datos ? datos["tipo"] : "";
    html = html + "<div class=\"tarjeta-tarifa\">" +
      "<span class=\"nombre-tarifa\">" + escaparHTML(nombre) + "</span>" +
      "<span class=\"valor-tarifa\">" + formatearTarifa(tarifas[clave], tipo) + "</span>";
    if (tipo === "factor") {
      html = html + "<span class=\"nota-tarifa\">Peso volumétrico = largo × alto × ancho ÷ " + formatearNumero(tarifas[clave]) + "</span>";
    }
    if (tipo === "porcentaje") {
      html = html + "<span class=\"nota-tarifa\">Sobre el subtotal</span>";
    }
    html = html + "</div>";
  });
  contenedor.innerHTML = html;
}

async function cargarTarifas() {
  ponerEstado("tarifas", "Cargando...");
  try {
    var respuesta = await obtenerTarifas();
    dibujarTarifas(respuesta["tarifas"]);
    ponerEstado("tarifas", "Tarifas vigentes");
  } catch (error) {
    ponerEstado("tarifas", "No se pudieron cargar las tarifas");
    mostrarErrorApi(error);
  }
}

/* ---------- Registro de peticiones ---------- */

function agregarBloqueRegistro(contenedor, etiqueta, texto) {
  var titulo = document.createElement("div");
  titulo.className = "etiqueta-bloque";
  titulo.textContent = etiqueta;
  var bloque = document.createElement("pre");
  bloque.className = "bloque-registro";
  bloque.textContent = texto;
  contenedor.appendChild(titulo);
  contenedor.appendChild(bloque);
}

function dibujarRegistro() {
  var hoja = document.getElementById("hoja-registro");
  if (!hoja) {
    return;
  }
  var total = registroPeticiones.length;
  ponerEstado("registro", total === 1 ? "1 petición" : total + " peticiones");
  hoja.innerHTML = "";

  if (total === 0) {
    hoja.innerHTML = "<p class=\"registro-vacio\">Aún no hay peticiones en esta sesión.</p>";
    return;
  }

  registroPeticiones.forEach(function (entrada, indice) {
    var detalles = document.createElement("details");
    detalles.className = "entrada-registro";
    if (entrada["abierta"] !== undefined) {
      detalles.open = entrada["abierta"];
    } else {
      detalles.open = indice === total - 1;
    }

    var codigo = entrada["codigo"];
    var esError = typeof codigo !== "number" || codigo >= 400;
    var hora = entrada["fecha"].toLocaleTimeString("es-MX", {
      "hour": "2-digit",
      "minute": "2-digit",
      "second": "2-digit"
    });

    var resumen = document.createElement("summary");
    resumen.innerHTML =
      "<span class=\"hora\">" + escaparHTML(hora) + "</span> " +
      "<span class=\"metodo metodo-" + entrada["metodo"].toLowerCase() + "\">" + escaparHTML(entrada["metodo"]) + "</span> " +
      escaparHTML(entrada["ruta"]) + " → " +
      "<span class=\"" + (esError ? "codigo-error" : "codigo-ok") + "\">" + escaparHTML(codigo) + "</span>";
    resumen.addEventListener("click", function () {
      entrada["abierta"] = !detalles.open;
    });
    detalles.appendChild(resumen);

    if (entrada["token"]) {
      agregarBloqueRegistro(detalles, "Authorization", entrada["token"]);
    }
    var enviado = entrada["enviado"];
    agregarBloqueRegistro(
      detalles,
      "JSON enviado",
      enviado === null || enviado === undefined ? "(sin cuerpo)" : JSON.stringify(enviado, null, 2)
    );
    var recibido = entrada["recibido"];
    agregarBloqueRegistro(
      detalles,
      "JSON recibido",
      recibido === null || recibido === undefined ? "(sin respuesta)" : JSON.stringify(recibido, null, 2)
    );
    hoja.appendChild(detalles);
  });

  hoja.scrollTop = hoja.scrollHeight;
}

function limpiarDatosDeSesion() {
  document.getElementById("form-nueva").reset();
  mostrarErroresFormulario(document.getElementById("form-nueva"), { "errores": [], "invalidos": [] });
  mostrarResultadoVacio("resultado-nueva");
  resultadoNuevaEsVistaPrevia = false;
  ponerEstado("nueva", "Listo");
  document.getElementById("cuerpo-tabla").innerHTML = "";
  cotizacionDetalle = null;
  cotizacionEditando = null;
  document.getElementById("form-perfil").reset();
  document.getElementById("form-password").reset();
  document.getElementById("perfil-numero").value = "";
  perfilActual = null;
  mostrarPestana("datos");
  document.getElementById("contenido-tarifas").innerHTML = "";
  ponerEstado("perfil", "Listo");
}

/* ---------- Sesión ---------- */

function obtenerUsuarioGuardado() {
  try {
    return JSON.parse(localStorage.getItem("usuario"));
  } catch (error) {
    return null;
  }
}

function borrarSesion() {
  localStorage.removeItem("token");
  localStorage.removeItem("usuario");
}

function mostrarLogin() {
  cerrarTodasLasVentanas();
  limpiarDatosDeSesion();
  cerrarMenuInicio();
  document.getElementById("escritorio").classList.add("oculto");
  document.getElementById("pantalla-login").classList.remove("oculto");
  document.getElementById("login-aviso").textContent = "";
  document.getElementById("login-usuario").focus();
}

function actualizarNombreMenu() {
  var usuario = obtenerUsuarioGuardado();
  var nombre = "";
  if (usuario) {
    nombre = usuario["nombre_completo"] || usuario["numero_control"];
  }
  document.getElementById("menu-usuario").textContent = nombre;
}

function mostrarEscritorio() {
  actualizarNombreMenu();
  document.getElementById("pantalla-login").classList.add("oculto");
  document.getElementById("escritorio").classList.remove("oculto");
}

function sesionExpirada() {
  borrarSesion();
  mostrarLogin();
  mostrarAviso("Sesión expirada", "Tu sesión expiró. Vuelve a iniciar sesión.");
}

async function iniciarSesion(evento) {
  evento.preventDefault();
  var campoUsuario = document.getElementById("login-usuario");
  var campoPassword = document.getElementById("login-password");
  var aviso = document.getElementById("login-aviso");
  var usuario = campoUsuario.value.trim();
  var password = campoPassword.value;

  aviso.textContent = "";
  if (usuario === "" || password === "") {
    aviso.textContent = "Escribe tu número de control y tu contraseña.";
    return;
  }

  try {
    var datos = await iniciarSesionApi(usuario, password);
    localStorage.setItem("token", datos["token"]);
    localStorage.setItem("usuario", JSON.stringify(datos["user"]));
    campoPassword.value = "";
    mostrarEscritorio();

    if (password === usuario) {
      var cambiar = await mostrarDialogo(
        "aviso",
        "Un consejito",
        datos["message"] + " Tu contraseña todavía es tu número de control. ¿Quieres cambiarla?",
        [{ "texto": "Cambiarla ahora", "valor": true }, { "texto": "Ahora no", "valor": false }]
      );
      if (cambiar) {
        abrirVentana("perfil");
        mostrarPestana("password");
        document.getElementById("password-actual").focus();
      }
    } else {
      mostrarExito(datos["message"]);
    }
  } catch (error) {
    mostrarErrorApi(error);
  }
}

async function cerrarSesion() {
  cerrarMenuInicio();
  var confirmar = await pedirConfirmacion("Cerrar sesión", "¿Quieres cerrar tu sesión?", "Cerrar sesión");
  if (!confirmar) {
    return;
  }
  borrarSesion();
  vaciarRegistro();
  mostrarLogin();
}

/* ---------- Inicio ---------- */

function prepararEventos() {
  document.getElementById("form-login").addEventListener("submit", iniciarSesion);
  document.getElementById("boton-inicio").addEventListener("click", alternarMenuInicio);
  document.getElementById("boton-cerrar-sesion").addEventListener("click", cerrarSesion);

  var formNueva = document.getElementById("form-nueva");
  formNueva.addEventListener("submit", guardarCotizacion);
  formNueva.addEventListener("input", alCambiarFormularioNueva);
  formNueva.addEventListener("change", alCambiarFormularioNueva);
  document.getElementById("boton-calcular").addEventListener("click", calcularCotizacion);
  mostrarResultadoVacio("resultado-nueva");

  document.getElementById("boton-actualizar-lista").addEventListener("click", cargarCotizaciones);
  document.getElementById("cuerpo-tabla").addEventListener("click", alClicEnTabla);

  document.getElementById("detalle-editar").addEventListener("click", function () {
    abrirEdicion(cotizacionDetalle["id"]);
  });
  document.getElementById("detalle-eliminar").addEventListener("click", function () {
    eliminarCotizacion(cotizacionDetalle["id"]);
  });

  var formEditar = document.getElementById("form-editar");
  formEditar.addEventListener("submit", guardarEdicion);
  formEditar.addEventListener("input", function (evento) {
    evento.target.classList.remove("campo-invalido");
  });
  document.getElementById("editar-cancelar").addEventListener("click", function () {
    cerrarVentana(obtenerVentana("editar"));
  });

  document.querySelectorAll(".pestana").forEach(function (pestana) {
    pestana.addEventListener("click", function () {
      mostrarPestana(pestana.getAttribute("data-pestana"));
    });
  });
  var formPerfil = document.getElementById("form-perfil");
  formPerfil.addEventListener("submit", guardarPerfil);
  formPerfil.addEventListener("input", function (evento) {
    evento.target.classList.remove("campo-invalido");
  });
  document.getElementById("perfil-deshacer").addEventListener("click", deshacerPerfil);
  document.getElementById("registro-limpiar").addEventListener("click", vaciarRegistro);
  var formPassword = document.getElementById("form-password");
  formPassword.addEventListener("submit", cambiarPassword);
  formPassword.addEventListener("input", function (evento) {
    evento.target.classList.remove("campo-invalido");
  });

  document.addEventListener("click", function (evento) {
    var objetivo = evento.target.closest("[data-abrir]");
    if (objetivo) {
      abrirVentana(objetivo.getAttribute("data-abrir"));
      cerrarMenuInicio();
    }
  });

  document.addEventListener("pointerdown", function (evento) {
    if (!evento.target.closest("#menu-inicio") && !evento.target.closest("#boton-inicio")) {
      cerrarMenuInicio();
    }
  });
}

async function arrancar() {
  prepararVentanas();
  prepararEventos();
  actualizarReloj();
  setInterval(actualizarReloj, 10000);

  if (localStorage.getItem("token")) {
    mostrarEscritorio();
  } else {
    mostrarLogin();
  }

  try {
    await verificarServidor();
  } catch (error) {
    mostrarErrorApi(error);
  }
}

document.addEventListener("DOMContentLoaded", arrancar);
