import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../servicios/formato.dart';
import '../tema/colores.dart';
import 'retro.dart';

class TicketDesglose extends StatelessWidget {
  final Map<String, dynamic> cotizacion;
  final String titulo;

  const TicketDesglose({super.key, required this.cotizacion, required this.titulo});

  Widget fila(String etiqueta, String valor, {bool separada = false}) {
    final estilo = Letras.normal();
    return Column(
      children: [
        if (separada) const LineaDiscontinua(),
        Padding(
          padding: EdgeInsets.only(top: separada ? 8 : 4, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(etiqueta, style: estilo)),
              const SizedBox(width: 12),
              Text(valor, style: estilo.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final paquetes = cotizacion['numero_paquetes'];
    final referencia = cotizacion['referencia'];

    return Biselado(
      arribaFuera: Colores.bordeOscuro,
      abajoFuera: Colores.bordeClaro,
      arribaDentro: Colores.bordeMedio,
      abajoDentro: Colores.bordeClaro,
      fondo: Colores.bordeClaro,
      relleno: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomPaint(
            painter: PintorRayas(color1: Colores.acento, color2: Colores.tituloFin, ancho: 8, angulo: 45),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                '♥ $titulo ♥',
                textAlign: TextAlign.center,
                style: Letras.pixel(
                  tamano: 17,
                  peso: FontWeight.w600,
                  color: Colores.bordeClaro,
                  sombras: const [Shadow(offset: Offset(1, 1), color: Colores.tituloInicio)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Text(
              '${formatearNumero(cotizacion['largo'])} × ${formatearNumero(cotizacion['alto'])} × '
              '${formatearNumero(cotizacion['ancho'])} cm · $paquetes ${paquetes == 1 ? 'paquete' : 'paquetes'}\n'
              '${nombreTipoEnvio(cotizacion['tipo_envio'])} · ${cotizacion['region_envio']}',
              textAlign: TextAlign.center,
              style: Letras.normal(),
            ),
          ),
          if (referencia != null && referencia != '')
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Text(
                '“$referencia”',
                textAlign: TextAlign.center,
                style: Letras.normal(estilo: FontStyle.italic, color: Colores.tituloInicio),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Column(
              children: [
                fila('Peso volumétrico unitario', '${formatearNumero(cotizacion['peso_volumetrico_unitario'])} kg'),
                fila('Peso volumétrico total', '${formatearNumero(cotizacion['peso_volumetrico_total'])} kg'),
                fila('Peso cobrable', '${formatearNumero(cotizacion['peso_cobrable_kg'])} kg'),
                fila('Costo base', formatearDinero(cotizacion['costo_base']), separada: true),
                fila('Costo por peso', formatearDinero(cotizacion['costo_peso_volumetrico'])),
                fila('Extra por tipo de envío', formatearDinero(cotizacion['costo_extra_envio'])),
                fila('Extra por región', formatearDinero(cotizacion['costo_extra_region'])),
                fila('Subtotal', formatearDinero(cotizacion['subtotal']), separada: true),
                fila('IVA', formatearDinero(cotizacion['iva'])),
                Container(height: 1, margin: const EdgeInsets.only(top: 0), color: Colores.bordeOscuro),
                const SizedBox(height: 1),
                Container(height: 1, color: Colores.bordeOscuro),
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          'Total',
                          style: Letras.pixel(tamano: 20, peso: FontWeight.w600, color: Colores.tituloInicio),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        formatearDinero(cotizacion['total']),
                        style: Letras.numeros(tamano: 20).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (cotizacion['created_at'] != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Text(
                'Creada el ${formatearFecha(cotizacion['created_at'])}',
                textAlign: TextAlign.center,
                style: Letras.normal(tamano: 13, color: Colores.textoSuave),
              ),
            ),
        ],
      ),
    );
  }
}

class ResultadoVacio extends StatelessWidget {
  final bool chica;

  const ResultadoVacio({super.key, required this.chica});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: chica ? 120 : 220),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colores.rosaMuyClaro,
        border: Border(
          top: BorderSide(color: Colores.bordeMedio),
          left: BorderSide(color: Colores.bordeMedio),
          bottom: BorderSide(color: Colores.bordeClaro),
          right: BorderSide(color: Colores.bordeClaro),
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(opacity: 0.6, child: SvgPicture.asset('assets/img/paquete.svg', width: 56, height: 56)),
          const SizedBox(height: 8),
          Text('Aún no hay cálculo', style: Letras.normal(color: Colores.textoSuave)),
        ],
      ),
    );
  }
}

class LineaDiscontinua extends StatelessWidget {
  const LineaDiscontinua({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      width: double.infinity,
      child: CustomPaint(painter: PintorDiscontinua()),
    );
  }
}

class PintorDiscontinua extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()..color = Colores.bordeMedio;
    for (double x = 0; x < size.width; x = x + 12) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 6, size.height), pincel);
    }
  }

  @override
  bool shouldRepaint(PintorDiscontinua anterior) => false;
}
