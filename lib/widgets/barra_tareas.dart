import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../servicios/formato.dart';
import '../tema/colores.dart';
import 'boton_retro.dart';
import 'retro.dart';

class BarraTareas extends StatelessWidget {
  final List<String> ventanas;
  final Map<String, String> titulos;
  final Map<String, String> iconos;
  final String? activa;
  final bool menuAbierto;
  final bool chica;
  final Key llaveInicio;
  final VoidCallback alTocarInicio;
  final ValueChanged<String> alTocarTarea;

  const BarraTareas({
    super.key,
    required this.ventanas,
    required this.titulos,
    required this.iconos,
    required this.activa,
    required this.menuAbierto,
    required this.chica,
    required this.llaveInicio,
    required this.alTocarInicio,
    required this.alTocarTarea,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        color: Colores.superficie,
        border: Border(top: BorderSide(color: Colores.bordeMedio)),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 3, 4, 4),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colores.bordeClaro)),
        ),
        child: Row(
          children: [
            BotonRetro(
              key: llaveInicio,
              presionado: menuAbierto,
              relleno: const EdgeInsets.fromLTRB(8, 4, 12, 4),
              alPresionar: alTocarInicio,
              hijo: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset('assets/img/corazon.svg', width: 20, height: 20),
                  const SizedBox(width: 6),
                  Text('Inicio', style: Letras.pixel(peso: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ClipRect(
                child: Row(
                  children: [
                    for (final nombre in ventanas) ...[botonTarea(nombre), const SizedBox(width: 4)],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            Reloj(chica: chica),
          ],
        ),
      ),
    );
  }

  Widget botonTarea(String nombre) {
    final presionado = nombre == activa;
    final estilo = Letras.normal(tamano: 14, alto: 1.2, peso: presionado ? FontWeight.bold : FontWeight.normal);
    final boton = BotonRetro(
      presionado: presionado,
      relleno: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      alPresionar: () => alTocarTarea(nombre),
      hijo: Row(
        mainAxisSize: chica ? MainAxisSize.min : MainAxisSize.max,
        children: [
          SvgPicture.asset(iconos[nombre]!, width: 18, height: 18),
          if (!chica) ...[
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                titulos[nombre]!,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: estilo,
              ),
            ),
          ],
        ],
      ),
    );
    return Flexible(
      child: Tooltip(
        message: titulos[nombre]!,
        child: chica ? boton : SizedBox(width: 170, child: boton),
      ),
    );
  }
}

class Reloj extends StatefulWidget {
  final bool chica;

  const Reloj({super.key, required this.chica});

  @override
  State<Reloj> createState() => _RelojState();
}

class _RelojState extends State<Reloj> {
  DateTime ahora = DateTime.now();
  Timer? temporizador;

  @override
  void initState() {
    super.initState();
    temporizador = Timer.periodic(const Duration(seconds: 10), (_) {
      setState(() => ahora = DateTime.now());
    });
  }

  @override
  void dispose() {
    temporizador?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: formatearFechaLarga(ahora),
      child: Container(
        height: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: widget.chica ? 7 : 11),
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Colores.bordeOscuro),
            left: BorderSide(color: Colores.bordeOscuro),
            bottom: BorderSide(color: Colores.bordeClaro),
            right: BorderSide(color: Colores.bordeClaro),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Latido(
              child: Text('♥', style: Letras.normal(tamano: 16, color: Colores.acento, alto: 1)),
            ),
            const SizedBox(width: 6),
            Text(formatearHora(ahora), style: Letras.consola(tamano: 21, alto: 1)),
          ],
        ),
      ),
    );
  }
}

class MenuInicio extends StatelessWidget {
  final String nombreUsuario;
  final ValueChanged<String> alAbrir;
  final VoidCallback alCerrarSesion;

  const MenuInicio({super.key, required this.nombreUsuario, required this.alAbrir, required this.alCerrarSesion});

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: Container(
        constraints: const BoxConstraints(minWidth: 240),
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
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 32,
                  alignment: Alignment.bottomCenter,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colores.tituloInicio, Colores.tituloFin],
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      'Paquetería ♥',
                      style: Letras.pixel(tamano: 18, peso: FontWeight.w600, color: Colores.bordeClaro),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          margin: const EdgeInsets.only(bottom: 2),
                          decoration: const BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colores.bordeMedio)),
                          ),
                          child: Text(nombreUsuario, style: Letras.normal(peso: FontWeight.bold)),
                        ),
                        OpcionMenu(
                          icono: 'assets/img/paquete.svg',
                          texto: 'Nueva cotización',
                          alTocar: () => alAbrir('nueva'),
                        ),
                        OpcionMenu(
                          icono: 'assets/img/carpeta.svg',
                          texto: 'Mis cotizaciones',
                          alTocar: () => alAbrir('lista'),
                        ),
                        OpcionMenu(
                          icono: 'assets/img/perfil.svg',
                          texto: 'Mi perfil',
                          alTocar: () => alAbrir('perfil'),
                        ),
                        OpcionMenu(
                          icono: 'assets/img/tarifas.svg',
                          texto: 'Tarifas',
                          alTocar: () => alAbrir('tarifas'),
                        ),
                        OpcionMenu(
                          icono: 'assets/img/registro.svg',
                          texto: 'Registro',
                          alTocar: () => alAbrir('registro'),
                        ),
                        Container(
                          height: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: Colores.bordeMedio),
                              bottom: BorderSide(color: Colores.bordeClaro),
                            ),
                          ),
                        ),
                        OpcionMenu(icono: 'assets/img/salir.svg', texto: 'Cerrar sesión', alTocar: alCerrarSesion),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OpcionMenu extends StatefulWidget {
  final String icono;
  final String texto;
  final VoidCallback alTocar;

  const OpcionMenu({super.key, required this.icono, required this.texto, required this.alTocar});

  @override
  State<OpcionMenu> createState() => _OpcionMenuState();
}

class _OpcionMenuState extends State<OpcionMenu> {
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
          color: encima ? Colores.tituloInicio : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            children: [
              SvgPicture.asset(widget.icono, width: 26, height: 26),
              const SizedBox(width: 10),
              Text(widget.texto, style: Letras.normal(color: encima ? Colores.bordeClaro : Colores.texto)),
            ],
          ),
        ),
      ),
    );
  }
}
