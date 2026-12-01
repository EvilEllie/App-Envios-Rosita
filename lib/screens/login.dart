import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../servicios/api.dart';
import '../servicios/sesion.dart';
import '../tema/colores.dart';
import '../widgets/boton_retro.dart';
import '../widgets/campo_retro.dart';
import '../widgets/dialogo_retro.dart';
import '../widgets/retro.dart';
import '../widgets/ventana_retro.dart';

class PantallaLogin extends StatefulWidget {
  final VoidCallback alEntrar;
  final VoidCallback alPedirCambioPassword;

  const PantallaLogin({super.key, required this.alEntrar, required this.alPedirCambioPassword});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final campoUsuario = TextEditingController();
  final campoPassword = TextEditingController();
  final focoPassword = FocusNode();
  String aviso = '';

  @override
  void dispose() {
    campoUsuario.dispose();
    campoPassword.dispose();
    focoPassword.dispose();
    super.dispose();
  }

  Future<void> iniciarSesion() async {
    final usuario = campoUsuario.text.trim();
    final password = campoPassword.text;

    setState(() => aviso = '');
    if (usuario == '' || password == '') {
      setState(() => aviso = 'Escribe tu número de control y tu contraseña.');
      return;
    }

    try {
      final datos = await iniciarSesionApi(usuario, password);
      await guardarToken(datos['token']);
      await guardarUsuario(datos['user']);
      campoPassword.clear();
      widget.alEntrar();

      if (password == usuario) {
        final cambiar = await mostrarDialogo(
          'aviso',
          'Un consejito',
          '${datos['message'] ?? ''} Tu contraseña todavía es tu número de control. ¿Quieres cambiarla?',
          [
            {'texto': 'Cambiarla ahora', 'valor': true},
            {'texto': 'Ahora no', 'valor': false},
          ],
        );
        if (cambiar == true) {
          widget.alPedirCambioPassword();
        }
      } else {
        mostrarExito(datos['message'] ?? '');
      }
    } catch (error) {
      mostrarErrorApi(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chica = MediaQuery.sizeOf(context).width <= 700;

    final ilustracion = Flotar(
      child: SvgPicture.asset('assets/img/sobre.svg', width: chica ? 72 : 110, height: chica ? 72 : 110),
    );

    final formulario = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: TextoBrillo(
            texto: '¡Hola de nuevo!',
            estilo: Letras.pixel(tamano: 26, peso: FontWeight.w600),
          ),
        ),
        const EtiquetaCampo('Número de control'),
        CampoRetro(
          controlador: campoUsuario,
          mayusculas: TextCapitalization.characters,
          autocompletar: const [AutofillHints.username],
          alEnviar: (_) => focoPassword.requestFocus(),
        ),
        const EtiquetaCampo('Contraseña'),
        CampoRetro(
          controlador: campoPassword,
          foco: focoPassword,
          esPassword: true,
          autocompletar: const [AutofillHints.password],
          alEnviar: (_) => iniciarSesion(),
        ),
        AvisoCampo(texto: aviso),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Align(
            alignment: Alignment.centerRight,
            child: BotonRetro(texto: 'Entrar', principal: true, alPresionar: iniciarSesion),
          ),
        ),
      ],
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: 480,
          child: VentanaRetro(
            titulo: 'Te damos la bienvenida',
            icono: 'assets/img/corazon.svg',
            desplazable: false,
            relleno: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: AutofillGroup(
              child: chica
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Center(child: ilustracion),
                        const SizedBox(height: 8),
                        formulario,
                      ],
                    )
                  : Row(
                      children: [
                        ilustracion,
                        const SizedBox(width: 20),
                        Expanded(child: formulario),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
