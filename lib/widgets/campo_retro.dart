import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
          inputFormatters: widget.maximo == null ? null : [LengthLimitingTextInputFormatter(widget.maximo)],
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
