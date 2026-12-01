import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tema/colores.dart';
import 'boton_retro.dart';
import 'retro.dart';
import 'ventana_retro.dart';

final llaveNavegador = GlobalKey<NavigatorState>();

const iconosDialogo = {
  'error': 'assets/img/error.svg',
  'exito': 'assets/img/exito.svg',
  'aviso': 'assets/img/aviso.svg',
  'pregunta': 'assets/img/pregunta.svg',
};

Future<dynamic> mostrarDialogo(
  String tipo,
  String titulo,
  String mensaje,
  List<Map<String, dynamic>> botones, {
  List<String> errores = const [],
}) async {
  final contexto = llaveNavegador.currentContext;
  final valorCancelar = botones.last['valor'];
  if (contexto == null) {
    return valorCancelar;
  }

  final resultado = await showGeneralDialog(
    context: contexto,
    barrierDismissible: false,
    barrierColor: Colores.fondoCapa,
    transitionDuration: const Duration(milliseconds: 150),
    transitionBuilder: (context, animacion, animacionSecundaria, hijo) {
      final curva = CurvedAnimation(parent: animacion, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curva,
        child: ScaleTransition(scale: Tween(begin: 0.94, end: 1.0).animate(curva), child: hijo),
      );
    },
    pageBuilder: (contextoDialogo, animacion, animacionSecundaria) {
      return DialogoRetro(tipo: tipo, titulo: titulo, mensaje: mensaje, botones: botones, errores: errores);
    },
  );
  return resultado ?? valorCancelar;
}

Future<dynamic> mostrarError(String titulo, String mensaje, [List<String> errores = const []]) {
  return mostrarDialogo('error', titulo, mensaje, [
    {'texto': 'Aceptar', 'valor': true},
  ], errores: errores);
}

Future<dynamic> mostrarExito(String mensaje) {
  return mostrarDialogo('exito', '¡Listo!', mensaje, [
    {'texto': 'Aceptar', 'valor': true},
  ]);
}

Future<dynamic> mostrarAviso(String titulo, String mensaje) {
  return mostrarDialogo('aviso', titulo, mensaje, [
    {'texto': 'Aceptar', 'valor': true},
  ]);
}

Future<bool> pedirConfirmacion(String titulo, String mensaje, [String textoSi = 'Aceptar']) async {
  final respuesta = await mostrarDialogo('pregunta', titulo, mensaje, [
    {'texto': textoSi, 'valor': true},
    {'texto': 'Cancelar', 'valor': false},
  ]);
  return respuesta == true;
}

Future<void> mostrarErrorApi(dynamic error) async {
  if (error is! Map) {
    await mostrarError('Algo salió mal', 'Algo salió mal, intenta más tarde.');
    return;
  }
  if (error['manejado'] == true) {
    return;
  }
  await mostrarError(error['titulo'], error['mensaje'], List<String>.from(error['errores'] ?? []));
}

class DialogoRetro extends StatelessWidget {
  final String tipo;
  final String titulo;
  final String mensaje;
  final List<Map<String, dynamic>> botones;
  final List<String> errores;

  const DialogoRetro({
    super.key,
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    required this.botones,
    required this.errores,
  });

  @override
  Widget build(BuildContext context) {
    final valorCancelar = botones.last['valor'];
    final anchoPantalla = MediaQuery.sizeOf(context).width;

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).pop(valorCancelar)},
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: anchoPantalla - 32 < 400 ? anchoPantalla - 32 : 400,
              child: VentanaRetro(
                titulo: titulo,
                desplazable: false,
                relleno: EdgeInsets.zero,
                alCerrar: () => Navigator.of(context).pop(valorCancelar),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SvgPicture.asset(iconosDialogo[tipo]!, width: 40, height: 40),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 8),
                                Text(mensaje, style: Letras.normal()),
                                if (errores.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  ListaPuntos(elementos: errores, estilo: Letras.normal()),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < botones.length; i++)
                            BotonRetro(
                              texto: botones[i]['texto'],
                              principal: i == 0,
                              autofocus: i == 0,
                              anchoMinimo: 96,
                              alPresionar: () => Navigator.of(context).pop(botones[i]['valor']),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
