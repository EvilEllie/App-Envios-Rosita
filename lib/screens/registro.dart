import 'dart:convert';

import 'package:flutter/material.dart';

import '../servicios/api.dart';
import '../servicios/formato.dart';
import '../tema/colores.dart';
import '../widgets/boton_retro.dart';
import '../widgets/retro.dart';

const coloresMetodo = {
  'GET': Colores.acento,
  'POST': Colores.tituloInicio,
  'PATCH': Colores.metodoPatch,
  'DELETE': Colores.metodoDelete,
};

String textoRegistro() {
  final total = registroPeticiones.length;
  return total == 1 ? '1 petición' : '$total peticiones';
}

class Registro extends StatefulWidget {
  final int cambios;
  final bool llena;

  const Registro({super.key, required this.cambios, required this.llena});

  @override
  State<Registro> createState() => _RegistroState();
}

class _RegistroState extends State<Registro> {
  final desplazamiento = ScrollController();

  @override
  void initState() {
    super.initState();
    bajarAlFinal();
  }

  @override
  void didUpdateWidget(Registro anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.cambios != widget.cambios) {
      bajarAlFinal();
    }
  }

  @override
  void dispose() {
    desplazamiento.dispose();
    super.dispose();
  }

  void bajarAlFinal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && desplazamiento.hasClients) {
        desplazamiento.jumpTo(desplazamiento.position.maxScrollExtent);
      }
    });
  }

  Widget bloque(String etiqueta, String texto) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 0, 2),
          child: Text(etiqueta, style: Letras.consola(color: Colores.tituloInicio)),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(18, 0, 0, 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: const BoxDecoration(
            color: Colores.rosaMuyClaro,
            border: Border(left: BorderSide(color: Colores.acento, width: 3)),
          ),
          child: Text(texto, style: Letras.consola(tamano: 17)),
        ),
      ],
    );
  }

  Widget entrada(int indice) {
    final datos = registroPeticiones[indice];
    final total = registroPeticiones.length;
    final abierta = datos['abierta'] ?? (indice == total - 1);
    final codigo = datos['codigo'];
    final esError = codigo is! int || codigo >= 400;
    final metodo = '${datos['metodo']}';
    final hora = formatearHora(datos['fecha'] as DateTime, conSegundos: true);
    final json = const JsonEncoder.withIndent('  ');

    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResumenRegistro(
            alTocar: () => setState(() => datos['abierta'] = !abierta),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: abierta ? '▼ ' : '▶ ', style: const TextStyle(fontSize: 12)),
                  TextSpan(
                    text: hora,
                    style: Letras.consola(color: Colores.horaRegistro),
                  ),
                  const TextSpan(text: ' '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 62),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      color: coloresMetodo[metodo] ?? Colores.acento,
                      child: Text(
                        metodo,
                        textAlign: TextAlign.center,
                        style: Letras.consola(color: Colores.bordeClaro),
                      ),
                    ),
                  ),
                  TextSpan(text: ' ${datos['ruta']} → '),
                  TextSpan(
                    text: '$codigo',
                    style: Letras.consola(color: esError ? Colores.error : Colores.codigoOk),
                  ),
                ],
              ),
              style: Letras.consola(),
            ),
          ),
          if (abierta) ...[
            if (datos['token'] != null) bloque('Authorization', '${datos['token']}'),
            bloque('JSON enviado', datos['enviado'] == null ? '(sin cuerpo)' : json.convert(datos['enviado'])),
            bloque('JSON recibido', datos['recibido'] == null ? '(sin respuesta)' : json.convert(datos['recibido'])),
          ],
          const SizedBox(height: 3),
          SizedBox(height: 1, child: CustomPaint(painter: PintorPunteadoLinea())),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget hoja;
    if (registroPeticiones.isEmpty) {
      hoja = Padding(
        padding: const EdgeInsets.all(8),
        child: Text('Aún no hay peticiones en esta sesión.', style: Letras.consola(color: Colores.sinDato)),
      );
    } else {
      hoja = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (var i = 0; i < registroPeticiones.length; i++) entrada(i)],
      );
    }

    hoja = Padding(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5), child: hoja);
    if (!widget.llena) {
      hoja = SizedBox(
        height: 420,
        child: SingleChildScrollView(controller: desplazamiento, child: hoja),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Wrap(
            children: [BotonRetro(texto: 'Limpiar', alPresionar: vaciarRegistro)],
          ),
        ),
        Hundido(relleno: EdgeInsets.zero, child: hoja),
      ],
    );
  }
}

class ResumenRegistro extends StatefulWidget {
  final VoidCallback alTocar;
  final Widget child;

  const ResumenRegistro({super.key, required this.alTocar, required this.child});

  @override
  State<ResumenRegistro> createState() => _ResumenRegistroState();
}

class _ResumenRegistroState extends State<ResumenRegistro> {
  bool encima = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => encima = true),
      onExit: (_) => setState(() => encima = false),
      child: GestureDetector(
        onTap: widget.alTocar,
        child: Container(
          color: encima ? Colores.rosaMuyClaro : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: widget.child,
        ),
      ),
    );
  }
}

class PintorPunteadoLinea extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()..color = Colores.bordeMedio;
    for (double x = 0; x < size.width; x = x + 6) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 3, size.height), pincel);
    }
  }

  @override
  bool shouldRepaint(PintorPunteadoLinea anterior) => false;
}
