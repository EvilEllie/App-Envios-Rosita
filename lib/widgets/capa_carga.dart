import 'dart:async';

import 'package:flutter/material.dart';

import '../tema/colores.dart';
import 'retro.dart';
import 'ventana_retro.dart';

int contadorCargas = 0;
Timer? temporizadorCarga;
Timer? temporizadorDespertar;
bool cargaVisible = false;
String textoCarga = 'Cargando...';

void Function()? alCambiarCarga;

void empezarCarga(String? texto) {
  contadorCargas = contadorCargas + 1;
  if (contadorCargas > 1) {
    return;
  }

  if (texto != null) {
    textoCarga = texto;
    cargaVisible = true;
    alCambiarCarga?.call();
    return;
  }

  textoCarga = 'Cargando...';
  temporizadorCarga = Timer(const Duration(milliseconds: 400), () {
    cargaVisible = true;
    alCambiarCarga?.call();
  });
  temporizadorDespertar = Timer(const Duration(seconds: 5), () {
    textoCarga = 'Despertando al servidor...';
    alCambiarCarga?.call();
  });
}

void terminarCarga() {
  contadorCargas = contadorCargas - 1;
  if (contadorCargas > 0) {
    return;
  }
  contadorCargas = 0;
  temporizadorCarga?.cancel();
  temporizadorDespertar?.cancel();
  cargaVisible = false;
  alCambiarCarga?.call();
}

class CapaCarga extends StatelessWidget {
  const CapaCarga({super.key});

  @override
  Widget build(BuildContext context) {
    final anchoPantalla = MediaQuery.sizeOf(context).width;
    return Positioned.fill(
      child: AbsorbPointer(
        child: Material(
          color: Colores.fondoCapa,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: anchoPantalla - 32 < 360 ? anchoPantalla - 32 : 360,
                child: VentanaRetro(
                  titulo: 'Un momentito...',
                  icono: 'assets/img/corazon.svg',
                  desplazable: false,
                  relleno: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(textoCarga, style: Letras.normal()),
                      const SizedBox(height: 10),
                      const BarraProgreso(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BarraProgreso extends StatefulWidget {
  const BarraProgreso({super.key});

  @override
  State<BarraProgreso> createState() => _BarraProgresoState();
}

class _BarraProgresoState extends State<BarraProgreso> with SingleTickerProviderStateMixin {
  late final AnimationController controlador;

  @override
  void initState() {
    super.initState();
    controlador = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
  }

  @override
  void dispose() {
    controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Hundido(
        relleno: const EdgeInsets.all(1),
        child: ClipRect(
          child: AnimatedBuilder(
            animation: controlador,
            builder: (context, hijo) {
              final paso = (controlador.value * 20).floor() / 20;
              return FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: paso, child: hijo);
            },
            child: CustomPaint(painter: PintorBloques(), size: Size.infinite),
          ),
        ),
      ),
    );
  }
}

class PintorBloques extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()..color = Colores.acento;
    for (double x = 0; x < size.width; x = x + 15) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 12, size.height), pincel);
    }
  }

  @override
  bool shouldRepaint(PintorBloques anterior) => false;
}
