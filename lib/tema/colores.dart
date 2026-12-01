import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Colores {
  static const fondoEscritorio = Color(0xFFF9C5D8);
  static const superficie = Color(0xFFFDE4EE);
  static const tituloInicio = Color(0xFFD6336C);
  static const tituloFin = Color(0xFFF783AC);
  static const tituloInactivoInicio = Color(0xFFB98A9E);
  static const tituloInactivoFin = Color(0xFFDCBAC8);
  static const bordeClaro = Color(0xFFFFFFFF);
  static const bordeOscuro = Color(0xFFA3375F);
  static const bordeMedio = Color(0xFFE3A3BD);
  static const texto = Color(0xFF3B1F2B);
  static const acento = Color(0xFFFF69B4);
  static const rosaMuyClaro = Color(0xFFFFF3F8);
  static const error = Color(0xFFC2255C);

  static const textoSuave = Color(0xFF7D5A69);
  static const sinDato = Color(0xFFB48A9C);
  static const horaRegistro = Color(0xFF9C7385);
  static const filaPar = Color(0xFFFDEBF3);
  static const filaEncima = Color(0xFFFBD3E4);
  static const lineaTabla = Color(0xFFF8D7E5);
  static const campoInvalido = Color(0xFFFFF0F5);
  static const rosaBrillo = Color(0xFFFFB3D6);
  static const rayaEstrellas = Color(0xFFFFD1E5);
  static const metodoPatch = Color(0xFFA855C7);
  static const metodoDelete = Color(0xFF7A1F42);
  static const codigoOk = Color(0xFF1F8A5B);

  static const sombraVentana = Color(0x40A3375F);
  static const sombraTarjeta = Color(0x2EA3375F);
  static const sombraBlinkie = Color(0x4DA3375F);
  static const sombraTitulo = Color(0x593B1F2B);
  static const fondoCapa = Color(0x383B1F2B);
  static const fondoEtiquetaIcono = Color(0xCCFFF3F8);
}

class Letras {
  static TextStyle normal({
    double tamano = 15,
    FontWeight peso = FontWeight.normal,
    Color color = Colores.texto,
    FontStyle estilo = FontStyle.normal,
    double? alto = 1.4,
  }) {
    return GoogleFonts.notoSans(fontSize: tamano, fontWeight: peso, fontStyle: estilo, color: color, height: alto);
  }

  static TextStyle pixel({
    double tamano = 15,
    FontWeight peso = FontWeight.normal,
    Color color = Colores.texto,
    List<Shadow>? sombras,
  }) {
    return GoogleFonts.pixelifySans(fontSize: tamano, fontWeight: peso, color: color, shadows: sombras);
  }

  static TextStyle numeros({double tamano = 20, Color color = Colores.tituloInicio}) {
    return GoogleFonts.notoSans(fontSize: tamano, fontWeight: FontWeight.bold, color: color);
  }

  static TextStyle consola({double tamano = 19, Color color = Colores.texto, double? alto = 1.15}) {
    return GoogleFonts.vt323(fontSize: tamano, color: color, height: alto);
  }
}
