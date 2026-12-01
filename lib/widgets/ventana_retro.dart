import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tema/colores.dart';
import 'retro.dart';

class VentanaRetro extends StatefulWidget {
  final String titulo;
  final String? icono;
  final Widget child;
  final String? textoEstado;
  final bool activa;
  final bool llenar;
  final bool desplazable;
  final EdgeInsets relleno;
  final VoidCallback? alMinimizar;
  final VoidCallback? alMaximizar;
  final VoidCallback? alCerrar;
  final GestureDragStartCallback? alEmpezarArrastre;
  final GestureDragUpdateCallback? alArrastrar;
  final VoidCallback? alDobleClicTitulo;

  const VentanaRetro({
    super.key,
    required this.titulo,
    this.icono,
    required this.child,
    this.textoEstado,
    this.activa = true,
    this.llenar = false,
    this.desplazable = true,
    this.relleno = const EdgeInsets.all(14),
    this.alMinimizar,
    this.alMaximizar,
    this.alCerrar,
    this.alEmpezarArrastre,
    this.alArrastrar,
    this.alDobleClicTitulo,
  });

  @override
  State<VentanaRetro> createState() => _VentanaRetroState();
}

class _VentanaRetroState extends State<VentanaRetro> {
  DateTime? ultimoClic;

  void revisarDobleClic(PointerDownEvent evento) {
    final ahora = DateTime.now();
    if (ultimoClic != null && ahora.difference(ultimoClic!) < const Duration(milliseconds: 400)) {
      ultimoClic = null;
      widget.alDobleClicTitulo?.call();
      return;
    }
    ultimoClic = ahora;
  }

  Widget construirBarraTitulo() {
    final colores = widget.activa
        ? const [Colores.tituloInicio, Colores.tituloFin]
        : const [Colores.tituloInactivoInicio, Colores.tituloInactivoFin];

    return GestureDetector(
      onPanStart: widget.alEmpezarArrastre,
      onPanUpdate: widget.alArrastrar,
      child: Container(
        constraints: const BoxConstraints(minHeight: 28),
        padding: const EdgeInsets.fromLTRB(6, 3, 3, 3),
        decoration: BoxDecoration(gradient: LinearGradient(colors: colores)),
        child: Row(
          children: [
            Expanded(
              child: Listener(
                onPointerDown: widget.alDobleClicTitulo == null ? null : revisarDobleClic,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    if (widget.icono != null) ...[
                      SvgPicture.asset(widget.icono!, width: 18, height: 18),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        widget.titulo,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: Letras.pixel(
                          tamano: 16,
                          peso: FontWeight.w600,
                          color: Colores.bordeClaro,
                          sombras: const [Shadow(offset: Offset(1, 1), color: Colores.sombraTitulo)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (widget.alMinimizar != null) BotonTitulo(simbolo: 'minimizar', alPresionar: widget.alMinimizar!),
            if (widget.alMaximizar != null) ...[
              const SizedBox(width: 2),
              BotonTitulo(simbolo: 'maximizar', alPresionar: widget.alMaximizar!),
            ],
            if (widget.alCerrar != null) ...[
              if (widget.alMinimizar != null || widget.alMaximizar != null) const SizedBox(width: 4),
              BotonTitulo(simbolo: 'cerrar', alPresionar: widget.alCerrar!),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget cuerpo = Padding(padding: widget.relleno, child: widget.child);
    if (widget.desplazable) {
      cuerpo = SingleChildScrollView(child: cuerpo);
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colores.superficie,
        boxShadow: [BoxShadow(color: Colores.sombraVentana, offset: Offset(4, 4))],
      ),
      child: Biselado(
        arribaFuera: Colores.bordeMedio,
        abajoFuera: Colores.texto,
        arribaDentro: Colores.bordeClaro,
        abajoDentro: Colores.bordeOscuro,
        relleno: const EdgeInsets.all(1),
        child: DefaultTextStyle.merge(
          style: Letras.normal(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              construirBarraTitulo(),
              Flexible(fit: widget.llenar ? FlexFit.tight : FlexFit.loose, child: cuerpo),
              if (widget.textoEstado != null) BarraEstado(texto: widget.textoEstado!),
            ],
          ),
        ),
      ),
    );
  }
}

class BarraEstado extends StatelessWidget {
  final String texto;

  const BarraEstado({super.key, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 2),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Colores.bordeMedio),
          left: BorderSide(color: Colores.bordeMedio),
          bottom: BorderSide(color: Colores.bordeClaro),
          right: BorderSide(color: Colores.bordeClaro),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      child: Text(
        texto,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: Letras.normal(tamano: 13),
      ),
    );
  }
}

class BotonTitulo extends StatefulWidget {
  final String simbolo;
  final VoidCallback alPresionar;

  const BotonTitulo({super.key, required this.simbolo, required this.alPresionar});

  @override
  State<BotonTitulo> createState() => _BotonTituloState();
}

class _BotonTituloState extends State<BotonTitulo> {
  bool hundido = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => hundido = true),
        onTapUp: (_) => setState(() => hundido = false),
        onTapCancel: () => setState(() => hundido = false),
        onTap: widget.alPresionar,
        child: SizedBox(
          width: 22,
          height: 20,
          child: Biselado(
            arribaFuera: hundido ? Colores.texto : Colores.bordeClaro,
            abajoFuera: hundido ? Colores.bordeClaro : Colores.texto,
            arribaDentro: hundido ? Colores.bordeOscuro : Colores.superficie,
            abajoDentro: hundido ? Colores.superficie : Colores.bordeOscuro,
            fondo: Colores.superficie,
            child: CustomPaint(painter: PintorSimbolo(widget.simbolo)),
          ),
        ),
      ),
    );
  }
}

class PintorSimbolo extends CustomPainter {
  final String simbolo;

  PintorSimbolo(this.simbolo);

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final pincel = Paint()..color = Colores.texto;

    if (simbolo == 'minimizar') {
      canvas.drawRect(Rect.fromCenter(center: centro + const Offset(0, 4), width: 8, height: 2), pincel);
    } else if (simbolo == 'maximizar') {
      final caja = Rect.fromCenter(center: centro, width: 10, height: 9);
      canvas.drawRect(Rect.fromLTWH(caja.left, caja.top, caja.width, 2), pincel);
      canvas.drawRect(Rect.fromLTWH(caja.left, caja.top, 1, caja.height), pincel);
      canvas.drawRect(Rect.fromLTWH(caja.right - 1, caja.top, 1, caja.height), pincel);
      canvas.drawRect(Rect.fromLTWH(caja.left, caja.bottom - 1, caja.width, 1), pincel);
    } else {
      for (final angulo in [0.785398, -0.785398]) {
        canvas.save();
        canvas.translate(centro.dx, centro.dy);
        canvas.rotate(angulo);
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: 10, height: 2), pincel);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(PintorSimbolo anterior) => anterior.simbolo != simbolo;
}
