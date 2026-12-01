import 'dart:convert';

import 'package:http/http.dart' as http;

import '../widgets/capa_carga.dart';
import 'sesion.dart';

const urlBase = 'https://api-paqueteria.onrender.com';

List<Map<String, dynamic>> registroPeticiones = [];

void Function()? alCambiarRegistro;
Future<void> Function()? alExpirarSesion;

String? recortarToken(String? token) {
  if (token == null || token.isEmpty) {
    return token;
  }
  final inicio = token.length > 6 ? token.substring(0, 6) : token;
  return '$inicio...';
}

dynamic ocultarDatosSensibles(dynamic valor) {
  if (valor is List) {
    return valor.map(ocultarDatosSensibles).toList();
  }
  if (valor is! Map) {
    return valor;
  }
  final copia = <String, dynamic>{};
  valor.forEach((clave, dato) {
    if (clave.toString().toLowerCase().contains('password')) {
      copia[clave] = '******';
    } else if (clave == 'token') {
      copia[clave] = recortarToken(dato?.toString());
    } else {
      copia[clave] = ocultarDatosSensibles(dato);
    }
  });
  return copia;
}

void agregarRegistro(Map<String, dynamic> entrada) {
  registroPeticiones.add(entrada);
  alCambiarRegistro?.call();
}

void vaciarRegistro() {
  registroPeticiones = [];
  alCambiarRegistro?.call();
}

Map<String, dynamic> crearError(
  int codigo,
  String titulo,
  String mensaje, {
  List<String> errores = const [],
  bool manejado = false,
}) {
  return {'codigo': codigo, 'titulo': titulo, 'mensaje': mensaje, 'errores': errores, 'manejado': manejado};
}

Future<dynamic> peticion(
  String metodo,
  String ruta, {
  Map<String, dynamic>? cuerpo,
  bool sinToken = false,
  String? textoCarga,
  String? mensaje401,
  String? mensaje404,
}) async {
  final encabezados = <String, String>{};
  final token = await leerToken();
  if (token != null && !sinToken) {
    encabezados['Authorization'] = 'Bearer $token';
  }

  final solicitud = http.Request(metodo, Uri.parse(urlBase + ruta));
  if (cuerpo != null) {
    encabezados['Content-Type'] = 'application/json';
  }
  solicitud.headers.addAll(encabezados);
  if (cuerpo != null) {
    solicitud.body = jsonEncode(cuerpo);
  }

  final entrada = <String, dynamic>{
    'fecha': DateTime.now(),
    'metodo': metodo,
    'ruta': ruta,
    'token': encabezados['Authorization'] != null ? 'Bearer ${recortarToken(token)}' : null,
    'enviado': ocultarDatosSensibles(cuerpo),
    'codigo': null,
    'recibido': null,
  };

  empezarCarga(textoCarga);

  final cliente = http.Client();
  http.Response respuesta;
  try {
    respuesta = await http.Response.fromStream(await cliente.send(solicitud));
  } catch (errorRed) {
    terminarCarga();
    entrada['codigo'] = 'Sin conexión';
    agregarRegistro(entrada);
    throw crearError(0, 'Algo salió mal', 'Algo salió mal, intenta más tarde.');
  } finally {
    cliente.close();
  }

  dynamic datos;
  try {
    datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
  } catch (errorJson) {
    datos = null;
  }
  terminarCarga();

  entrada['codigo'] = respuesta.statusCode;
  entrada['recibido'] = ocultarDatosSensibles(datos);
  agregarRegistro(entrada);

  final codigo = respuesta.statusCode;
  if (codigo >= 200 && codigo < 300) {
    return datos;
  }

  var mensajeApi = '';
  var errores = <String>[];
  if (datos is Map) {
    if (datos['error'] != null && datos['error'] != '') {
      mensajeApi = datos['error'].toString();
    }
    if (datos['errors'] is List) {
      errores = (datos['errors'] as List).map((error) => error.toString()).toList();
    }
  }

  if (codigo == 400) {
    if (errores.length > 1) {
      throw crearError(400, 'Revisa los datos', 'Hay algunos detalles por corregir:', errores: errores);
    }
    var mensaje = mensajeApi;
    if (mensaje == '') {
      mensaje = errores.isNotEmpty ? errores[0] : 'Los datos enviados no son válidos.';
    }
    throw crearError(400, 'Revisa los datos', mensaje);
  }

  if (codigo == 401) {
    if (mensaje401 != null) {
      throw crearError(401, 'No se pudo continuar', mensaje401);
    }
    await alExpirarSesion?.call();
    throw crearError(401, 'Sesión expirada', 'Tu sesión expiró', manejado: true);
  }

  if (codigo == 403) {
    throw crearError(403, 'Acceso denegado', mensajeApi != '' ? mensajeApi : 'No tienes permiso para hacer esto.');
  }

  if (codigo == 404) {
    throw crearError(404, 'No encontrada', mensaje404 ?? 'La cotización no existe.');
  }

  throw crearError(codigo, 'Algo salió mal', 'Algo salió mal, intenta más tarde.');
}

Future<dynamic> verificarServidor() {
  return peticion('GET', '/health', sinToken: true, textoCarga: 'Despertando al servidor...');
}

Future<dynamic> simularCotizacion(Map<String, dynamic> datos) {
  return peticion('POST', '/api/cotizaciones/simular', cuerpo: datos);
}

Future<dynamic> guardarCotizacionApi(Map<String, dynamic> datos) {
  return peticion('POST', '/api/cotizaciones', cuerpo: datos);
}

Future<dynamic> listarCotizaciones() {
  return peticion('GET', '/api/cotizaciones');
}

Future<dynamic> obtenerCotizacion(dynamic id) {
  return peticion('GET', '/api/cotizaciones/$id');
}

Future<dynamic> editarCotizacionApi(dynamic id, Map<String, dynamic> cambios) {
  return peticion('PATCH', '/api/cotizaciones/$id', cuerpo: cambios);
}

Future<dynamic> eliminarCotizacionApi(dynamic id) {
  return peticion('DELETE', '/api/cotizaciones/$id');
}

const mensajeNoEncontrado = 'No se encontró la información solicitada.';

Future<dynamic> obtenerTarifas() {
  return peticion('GET', '/api/cotizaciones/tarifas', mensaje404: mensajeNoEncontrado);
}

Future<dynamic> obtenerPerfil() {
  return peticion('GET', '/api/perfil', mensaje404: mensajeNoEncontrado);
}

Future<dynamic> actualizarPerfilApi(Map<String, dynamic> cambios) {
  return peticion('PATCH', '/api/perfil', cuerpo: cambios, mensaje404: mensajeNoEncontrado);
}

Future<dynamic> cambiarPasswordApi(String actual, String nueva) {
  return peticion(
    'PATCH',
    '/api/perfil/password',
    cuerpo: {'password_actual': actual, 'password_nueva': nueva},
    mensaje401: 'La contraseña actual es incorrecta.',
    mensaje404: mensajeNoEncontrado,
  );
}

Future<dynamic> iniciarSesionApi(String usuario, String password) {
  return peticion(
    'POST',
    '/api/auth/login',
    cuerpo: {'usuario': usuario, 'password': password},
    sinToken: true,
    mensaje401: 'Credenciales inválidas',
  );
}
