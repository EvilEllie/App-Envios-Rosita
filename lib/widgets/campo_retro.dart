import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tema/colores.dart';
import 'retro.dart';

class CampoRetro extends StatefulWidget {
  final TextEditingController controlador;
  final bool esPassword;
  final bool soloLectura;
  final bool invalido;
  final TextInputType? teclado;
  final int? maximo;
  final TextCapitalization mayusculas;
  final FocusNode? foco;
  final bool autofocus;
  final ValueChanged<String>? alCambiar;
  final ValueChanged<String>? alEnviar;
  final List<String>? autocompletar;
  final bool soloNumeros;

  const CampoRetro({
    super.key,
    required this.controlador,
    this.esPassword = false,
    this.soloLectura = false,
    this.invalido = false,
    this.teclado,
    this.maximo,
    this.mayusculas = TextCapitalization.none,
    this.foco,
    this.autofocus = false,
    this.alCambiar,
    this.alEnviar,
    this.autocompletar,
    this.soloNumeros = false,
  });

  @override
  State<CampoRetro> createState() => _CampoRetroState();
}

class _CampoRetroState extends State<CampoRetro> {
  FocusNode? focoPropio;
  bool enfocado = false;

  FocusNode get foco => widget.foco ?? (focoPropio ??= FocusNode());

  @override
  void initState() {
    super.initState();
    foco.addListener(alCambiarFoco);
  }

  void alCambiarFoco() {
    setState(() => enfocado = foco.hasFocus);
  }

  @override
  void dispose() {
    foco.removeListener(alCambiarFoco);
    focoPropio?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var fondo = Colores.bordeClaro;
    if (widget.soloLectura) {
      fondo = Colores.rosaMuyClaro;
    } else if (widget.invalido) {
      fondo = Colores.campoInvalido;
    }

    Color? colorContorno;
    if (widget.invalido) {
      colorContorno = Colores.error;
    } else if (enfocado) {
      colorContorno = Colores.acento;
    }

    return CustomPaint(
      foregroundPainter: colorContorno == null ? null : PintorContorno(color: colorContorno),
      child: Biselado(
        arribaFuera: Colores.bordeOscuro,
        abajoFuera: Colores.bordeClaro,
        arribaDentro: Colores.bordeMedio,
        abajoDentro: Colores.rosaMuyClaro,
        fondo: fondo,
        relleno: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: TextField(
          controller: widget.controlador,
          focusNode: foco,
          autofocus: widget.autofocus,
          obscureText: widget.esPassword,
          readOnly: widget.soloLectura,
          keyboardType: widget.teclado,
          textCapitalization: widget.mayusculas,
          autofillHints: widget.autocompletar,
          inputFormatters: [
            if (widget.maximo != null) LengthLimitingTextInputFormatter(widget.maximo),
            if (widget.soloNumeros) FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
          ],
          style: Letras.normal(color: widget.soloLectura ? Colores.textoSuave : Colores.texto, alto: 1.2),
          cursorColor: Colores.texto,
          cursorWidth: 1,
          decoration: const InputDecoration.collapsed(hintText: null),
          onChanged: widget.alCambiar,
          onSubmitted: widget.alEnviar,
        ),
      ),
    );
  }
}

class EtiquetaCampo extends StatelessWidget {
  final String texto;
  final String? opcional;

  const EtiquetaCampo(this.texto, {super.key, this.opcional});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: texto),
            if (opcional != null)
              TextSpan(
                text: ' $opcional',
                style: Letras.normal(color: Colores.textoSuave),
              ),
          ],
        ),
        style: Letras.normal(peso: FontWeight.bold),
      ),
    );
  }
}

class AvisoCampo extends StatelessWidget {
  final String texto;
  final List<String> errores;

  const AvisoCampo({super.key, this.texto = '', this.errores = const []});

  @override
  Widget build(BuildContext context) {
    final estilo = Letras.normal(peso: FontWeight.bold, color: Colores.error);
    return Container(
      constraints: const BoxConstraints(minHeight: 21),
      margin: const EdgeInsets.only(top: 8),
      alignment: Alignment.centerLeft,
      child: errores.isNotEmpty ? ListaPuntos(elementos: errores, estilo: estilo) : Text(texto, style: estilo),
    );
  }
}

class SelectorRetro extends StatefulWidget {
  final String valor;
  final List<List<String>> opciones;
  final ValueChanged<String> alCambiar;
  final bool invalido;

  const SelectorRetro({
    super.key,
    required this.valor,
    required this.opciones,
    required this.alCambiar,
    this.invalido = false,
  });

  @override
  State<SelectorRetro> createState() => _SelectorRetroState();
}

class _SelectorRetroState extends State<SelectorRetro> {
  final foco = FocusNode();
  bool enfocado = false;

  @override
  void initState() {
    super.initState();
    foco.addListener(() => setState(() => enfocado = foco.hasFocus));
  }

  @override
  void dispose() {
    foco.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color? colorContorno;
    if (widget.invalido) {
      colorContorno = Colores.error;
    } else if (enfocado) {
      colorContorno = Colores.acento;
    }

    return CustomPaint(
      foregroundPainter: colorContorno == null ? null : PintorContorno(color: colorContorno),
      child: Stack(
        children: [
          Biselado(
            arribaFuera: Colores.bordeOscuro,
            abajoFuera: Colores.bordeClaro,
            arribaDentro: Colores.bordeMedio,
            abajoDentro: Colores.rosaMuyClaro,
            fondo: widget.invalido ? Colores.campoInvalido : Colores.bordeClaro,
            relleno: const EdgeInsets.fromLTRB(6, 4, 26, 4),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: widget.valor,
                focusNode: foco,
                isExpanded: true,
                isDense: true,
                icon: const SizedBox.shrink(),
                dropdownColor: Colores.bordeClaro,
                focusColor: Colors.transparent,
                borderRadius: BorderRadius.zero,
                elevation: 2,
                style: Letras.normal(alto: 1.2),
                items: [
                  for (final opcion in widget.opciones) DropdownMenuItem(value: opcion[0], child: Text(opcion[1])),
                ],
                onChanged: (valor) {
                  if (valor != null) {
                    widget.alCambiar(valor);
                  }
                },
              ),
            ),
          ),
          Positioned(
            right: 2,
            top: 2,
            bottom: 2,
            width: 20,
            child: IgnorePointer(child: SvgPicture.asset('assets/img/flecha.svg', fit: BoxFit.fill)),
          ),
        ],
      ),
    );
  }
}

class GrupoCampos extends StatelessWidget {
  final String titulo;
  final Widget child;

  const GrupoCampos({super.key, required this.titulo, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 9),
            decoration: const BoxDecoration(
              border: Border(
                right: BorderSide(color: Colores.bordeClaro),
                bottom: BorderSide(color: Colores.bordeClaro),
              ),
            ),
            child: Container(
              decoration: BoxDecoration(border: Border.all(color: Colores.bordeMedio)),
              child: Container(
                padding: const EdgeInsets.fromLTRB(11, 12, 11, 11),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colores.bordeClaro),
                    left: BorderSide(color: Colores.bordeClaro),
                  ),
                ),
                child: child,
              ),
            ),
          ),
          Positioned(
            left: 8,
            top: 0,
            child: Container(
              color: Colores.superficie,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(titulo, style: Letras.pixel(color: Colores.tituloInicio).copyWith(height: 1.2)),
            ),
          ),
        ],
      ),
    );
  }
}
