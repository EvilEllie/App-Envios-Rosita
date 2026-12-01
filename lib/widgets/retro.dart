import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/colores.dart';

class Biselado extends StatelessWidget {
  final Color arribaFuera;
  final Color abajoFuera;
  final Color arribaDentro;
  final Color abajoDentro;
  final Color? fondo;
  final EdgeInsets relleno;
  final List<BoxShadow>? sombras;
  final Widget child;

  const Biselado({
    super.key,
    required this.arribaFuera,
    required this.abajoFuera,
    required this.arribaDentro,
    required this.abajoDentro,
    this.fondo,
    this.relleno = EdgeInsets.zero,
    this.sombras,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: fondo,
        boxShadow: sombras,
        border: Border(
          top: BorderSide(color: arribaFuera),
          left: BorderSide(color: arribaFuera),
          bottom: BorderSide(color: abajoFuera),
          right: BorderSide(color: abajoFuera),
        ),
      ),
      child: Container(
        padding: relleno,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: arribaDentro),
            left: BorderSide(color: arribaDentro),
            bottom: BorderSide(color: abajoDentro),
            right: BorderSide(color: abajoDentro),
          ),
        ),
        child: child,
      ),
    );
  }
}

class Hundido extends StatelessWidget {
  final Color fondo;
  final EdgeInsets relleno;
  final Widget child;

  const Hundido({super.key, this.fondo = Colores.bordeClaro, this.relleno = EdgeInsets.zero, required this.child});

  @override
  Widget build(BuildContext context) {
    return Biselado(
      arribaFuera: Colores.bordeOscuro,
      abajoFuera: Colores.bordeClaro,
      arribaDentro: Colores.bordeMedio,
      abajoDentro: fondo,
      fondo: fondo,
      relleno: relleno,
      child: child,
    );
  }
}

class PintorContorno extends CustomPainter {
  final Color color;
  final double grosor;
  final double desfase;

  PintorContorno({required this.color, this.grosor = 2, this.desfase = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor;
    canvas.drawRect((Offset.zero & size).inflate(desfase + grosor / 2), pincel);
  }

  @override
  bool shouldRepaint(PintorContorno anterior) {
    return anterior.color != color || anterior.grosor != grosor || anterior.desfase != desfase;
  }
}

class PintorPunteado extends CustomPainter {
  final double margen;

  PintorPunteado({this.margen = 5});

  @override
  void paint(Canvas canvas, Size size) {
    final rectangulo = (Offset.zero & size).deflate(margen);
    final pincel = Paint()..color = Colores.texto;
    for (var x = rectangulo.left; x < rectangulo.right; x = x + 2) {
      canvas.drawRect(Rect.fromLTWH(x, rectangulo.top, 1, 1), pincel);
      canvas.drawRect(Rect.fromLTWH(x, rectangulo.bottom - 1, 1, 1), pincel);
    }
    for (var y = rectangulo.top; y < rectangulo.bottom; y = y + 2) {
      canvas.drawRect(Rect.fromLTWH(rectangulo.left, y, 1, 1), pincel);
      canvas.drawRect(Rect.fromLTWH(rectangulo.right - 1, y, 1, 1), pincel);
    }
  }

  @override
  bool shouldRepaint(PintorPunteado anterior) => anterior.margen != margen;
}

class PintorRayas extends CustomPainter {
  final Color color1;
  final Color color2;
  final double ancho;
  final double angulo;

  PintorRayas({required this.color1, required this.color2, required this.ancho, this.angulo = 90});

  @override
  void paint(Canvas canvas, Size size) {
    final rectangulo = Offset.zero & size;
    canvas.save();
    canvas.clipRect(rectangulo);
    canvas.drawRect(rectangulo, Paint()..color = color2);

    final radianes = angulo * math.pi / 180;
    final largoGradiente = (size.width * math.sin(radianes)).abs() + (size.height * math.cos(radianes)).abs();
    final largo = size.width + size.height;

    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(radianes - math.pi / 2);

    var x = -largoGradiente / 2;
    while (x > -largo) {
      x = x - ancho * 2;
    }
    final pincel = Paint()..color = color1;
    while (x < largo) {
      canvas.drawRect(Rect.fromLTWH(x, -largo, ancho, largo * 2), pincel);
      x = x + ancho * 2;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorRayas anterior) {
    return anterior.color1 != color1 ||
        anterior.color2 != color2 ||
        anterior.ancho != ancho ||
        anterior.angulo != angulo;
  }
}

class PintorAjedrez extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colores.superficie);
    final pincel = Paint()..color = Colores.rosaMuyClaro;
    for (var fila = 0; fila * 2 < size.height; fila++) {
      for (var columna = 0; columna * 2 < size.width; columna++) {
        if ((fila + columna) % 2 == 0) {
          canvas.drawRect(Rect.fromLTWH(columna * 2.0, fila * 2.0, 2, 2), pincel);
        }
      }
    }
  }

  @override
  bool shouldRepaint(PintorAjedrez anterior) => false;
}

class PintorPatron extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colores.fondoEscritorio);

    final corazon = Path()
      ..moveTo(12, 19)
      ..cubicTo(12, 19, 6, 15, 6, 11)
      ..cubicTo(6, 9.1, 7.4, 7.8, 9.1, 7.8)
      ..cubicTo(10.3, 7.8, 11.4, 8.5, 12, 9.6)
      ..cubicTo(12.6, 8.5, 13.7, 7.8, 14.9, 7.8)
      ..cubicTo(16.6, 7.8, 18, 9.1, 18, 11)
      ..cubicTo(18, 15, 12, 19, 12, 19)
      ..close();
    final estrella = Path()
      ..moveTo(36, 30)
      ..lineTo(37.2, 33.3)
      ..lineTo(40.5, 34.5)
      ..lineTo(37.2, 35.7)
      ..lineTo(36, 39)
      ..lineTo(34.8, 35.7)
      ..lineTo(31.5, 34.5)
      ..lineTo(34.8, 33.3)
      ..close();

    final rosa = Paint()..color = const Color(0xFFF7A8C8);
    final blancoEstrella = Paint()..color = const Color(0xD9FFFFFF);
    final blancoPunto = Paint()..color = const Color(0xB3FFFFFF);

    for (double y = 0; y < size.height; y = y + 48) {
      for (double x = 0; x < size.width; x = x + 48) {
        canvas.save();
        canvas.translate(x, y);
        canvas.drawPath(corazon, rosa);
        canvas.drawPath(estrella, blancoEstrella);
        canvas.drawCircle(const Offset(36, 10), 1.5, blancoPunto);
        canvas.drawCircle(const Offset(10, 38), 1.5, rosa);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(PintorPatron anterior) => false;
}

class TextoBrillo extends StatefulWidget {
  final String texto;
  final TextStyle estilo;

  const TextoBrillo({super.key, required this.texto, required this.estilo});

  @override
  State<TextoBrillo> createState() => _TextoBrilloState();
}

class _TextoBrilloState extends State<TextoBrillo> with SingleTickerProviderStateMixin {
  late final AnimationController controlador;
  Timer? temporizador;
  bool estrellaVisible = true;

  @override
  void initState() {
    super.initState();
    controlador = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
    temporizador = Timer.periodic(const Duration(milliseconds: 600), (_) {
      setState(() => estrellaVisible = !estrellaVisible);
    });
  }

  @override
  void dispose() {
    controlador.dispose();
    temporizador?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: AnimatedBuilder(
              animation: controlador,
              builder: (context, hijo) {
                return ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (limites) {
                    return const LinearGradient(
                      colors: [
                        Colores.tituloInicio,
                        Colores.acento,
                        Colores.rosaBrillo,
                        Colores.acento,
                        Colores.tituloInicio,
                      ],
                      tileMode: TileMode.repeated,
                    ).createShader(
                      Rect.fromLTWH(-limites.width * 2 * controlador.value, 0, limites.width * 2, limites.height),
                    );
                  },
                  child: hijo,
                );
              },
              child: Text(widget.texto, style: widget.estilo.copyWith(color: Colors.white)),
            ),
          ),
          TextSpan(
            text: ' ✧',
            style: widget.estilo.copyWith(color: estrellaVisible ? Colores.acento : Colors.transparent),
          ),
        ],
      ),
    );
  }
}

class Flotar extends StatefulWidget {
  final Widget child;

  const Flotar({super.key, required this.child});

  @override
  State<Flotar> createState() => _FlotarState();
}

class _FlotarState extends State<Flotar> with SingleTickerProviderStateMixin {
  late final AnimationController controlador;

  @override
  void initState() {
    super.initState();
    controlador = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controlador,
      builder: (context, hijo) {
        final subida = (1 - math.cos(controlador.value * 2 * math.pi)) / 2;
        return Transform.translate(offset: Offset(0, -6 * subida), child: hijo);
      },
      child: widget.child,
    );
  }
}

class Latido extends StatefulWidget {
  final Widget child;

  const Latido({super.key, required this.child});

  @override
  State<Latido> createState() => _LatidoState();
}

class _LatidoState extends State<Latido> with SingleTickerProviderStateMixin {
  late final AnimationController controlador;

  @override
  void initState() {
    super.initState();
    controlador = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  }

  @override
  void dispose() {
    controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controlador,
      builder: (context, hijo) {
        final t = controlador.value;
        var escala = 1.0;
        if (t < 0.15) {
          escala = 1 + 0.25 * Curves.easeInOut.transform(t / 0.15);
        } else if (t < 0.3) {
          escala = 1.25 - 0.25 * Curves.easeInOut.transform((t - 0.15) / 0.15);
        }
        return Transform.scale(scale: escala, child: hijo);
      },
      child: widget.child,
    );
  }
}

class ListaPuntos extends StatelessWidget {
  final List<String> elementos;
  final TextStyle estilo;

  const ListaPuntos({super.key, required this.elementos, required this.estilo});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final elemento in elementos)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 20,
                child: Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: Text('•', style: estilo, textAlign: TextAlign.right),
                ),
              ),
              Expanded(child: Text(elemento, style: estilo)),
            ],
          ),
      ],
    );
  }
}
