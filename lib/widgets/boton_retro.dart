import 'package:flutter/material.dart';

import '../tema/colores.dart';
import 'retro.dart';

class BotonRetro extends StatefulWidget {
  final String? texto;
  final Widget? hijo;
  final VoidCallback? alPresionar;
  final bool principal;
  final bool chico;
  final bool presionado;
  final bool autofocus;
  final EdgeInsets? relleno;
  final double? anchoMinimo;
  final double? ancho;

  const BotonRetro({
    super.key,
    this.texto,
    this.hijo,
    required this.alPresionar,
    this.principal = false,
    this.chico = false,
    this.presionado = false,
    this.autofocus = false,
    this.relleno,
    this.anchoMinimo,
    this.ancho,
  });

  @override
  State<BotonRetro> createState() => _BotonRetroState();
}

class _BotonRetroState extends State<BotonRetro> {
  bool hundido = false;
  bool mostrarFoco = false;

  void cambiarHundido(bool valor) {
    if (widget.alPresionar != null) {
      setState(() => hundido = valor);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activo = widget.alPresionar != null;
    final abajo = (hundido && activo) || widget.presionado;

    var relleno =
        widget.relleno ??
        (widget.chico
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 2)
            : const EdgeInsets.symmetric(horizontal: 18, vertical: 6));
    relleno = EdgeInsets.fromLTRB(relleno.left - 2, relleno.top - 2, relleno.right - 2, relleno.bottom - 2);
    if (abajo) {
      relleno = EdgeInsets.fromLTRB(relleno.left + 1, relleno.top + 1, relleno.right - 1, relleno.bottom - 1);
    }

    final estilo = Letras.pixel(
      tamano: widget.chico ? 13 : 15,
      peso: widget.principal ? FontWeight.w600 : FontWeight.normal,
      color: activo ? Colores.texto : Colores.bordeMedio,
      sombras: activo ? null : const [Shadow(offset: Offset(1, 1), color: Colores.bordeClaro)],
    );

    Widget contenido = widget.hijo ?? Text(widget.texto ?? '', style: estilo, textAlign: TextAlign.center);
    contenido = DefaultTextStyle.merge(style: estilo, child: contenido);

    final principalHundido = widget.principal && hundido && activo;
    Widget caja = Biselado(
      arribaFuera: abajo ? Colores.bordeOscuro : Colores.bordeClaro,
      abajoFuera: abajo ? Colores.bordeClaro : Colores.bordeOscuro,
      arribaDentro: principalHundido ? Colors.transparent : (abajo ? Colores.bordeMedio : Colores.rosaMuyClaro),
      abajoDentro: principalHundido ? Colors.transparent : (abajo ? Colores.rosaMuyClaro : Colores.bordeMedio),
      relleno: relleno,
      child: Center(widthFactor: 1, heightFactor: 1, child: contenido),
    );

    caja = CustomPaint(
      painter: widget.presionado ? PintorAjedrez() : null,
      child: ColoredBox(color: widget.presionado ? Colors.transparent : Colores.superficie, child: caja),
    );

    if (mostrarFoco) {
      caja = CustomPaint(foregroundPainter: PintorPunteado(), child: caja);
    }

    if (widget.principal) {
      caja = CustomPaint(
        foregroundPainter: PintorContorno(color: Colores.texto, grosor: 1, desfase: 0),
        child: caja,
      );
    }

    caja = ConstrainedBox(
      constraints: BoxConstraints(minHeight: widget.chico ? 26 : 32, minWidth: widget.anchoMinimo ?? 0),
      child: caja,
    );
    if (widget.ancho != null) {
      caja = SizedBox(width: widget.ancho, child: caja);
    }

    return FocusableActionDetector(
      enabled: activo,
      autofocus: widget.autofocus,
      mouseCursor: activo ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onShowFocusHighlight: (valor) => setState(() => mostrarFoco = valor),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (intento) {
            widget.alPresionar?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        onTapDown: (_) => cambiarHundido(true),
        onTapUp: (_) => cambiarHundido(false),
        onTapCancel: () => cambiarHundido(false),
        onTap: widget.alPresionar,
        child: caja,
      ),
    );
  }
}
