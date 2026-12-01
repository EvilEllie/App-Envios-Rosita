import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

Future<String?> leerToken() async {
  final preferencias = await SharedPreferences.getInstance();
  return preferencias.getString('token');
}

Future<void> guardarToken(String token) async {
  final preferencias = await SharedPreferences.getInstance();
  await preferencias.setString('token', token);
}

Future<Map<String, dynamic>?> leerUsuario() async {
  final preferencias = await SharedPreferences.getInstance();
  final texto = preferencias.getString('usuario');
  if (texto == null) {
    return null;
  }
  try {
    return jsonDecode(texto);
  } catch (error) {
    return null;
  }
}

Future<void> guardarUsuario(Map<String, dynamic> usuario) async {
  final preferencias = await SharedPreferences.getInstance();
  await preferencias.setString('usuario', jsonEncode(usuario));
}

Future<void> borrarSesion() async {
  final preferencias = await SharedPreferences.getInstance();
  await preferencias.remove('token');
  await preferencias.remove('usuario');
}
