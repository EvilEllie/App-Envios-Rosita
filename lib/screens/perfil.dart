import 'package:flutter/material.dart';

import '../servicios/api.dart';
import '../servicios/sesion.dart';
import '../tema/colores.dart';
import '../widgets/boton_retro.dart';
import '../widgets/campo_retro.dart';
import '../widgets/dialogo_retro.dart';

const camposPerfil = ['nombre_completo', 'email', 'telefono', 'direccion', 'ciudad', 'estado', 'codigo_postal'];

final soloLetras = RegExp(r"^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ .'-]+$");

bool esCorreoValido(String correo) {
  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(correo);
}

class Perfil extends StatefulWidget {
  final int recargas;
  final int pedidosPassword;
  final ValueChanged<String> ponerEstado;
  final VoidCallback alActualizarUsuario;

  const Perfil({
    super.key,
    required this.recargas,
    required this.pedidosPassword,
    required this.ponerEstado,
    required this.alActualizarUsuario,
  });

  @override
  State<Perfil> createState() => _PerfilState();
}

class _PerfilState extends State<Perfil> {
  final campos = {
    for (final campo in [...camposPerfil, 'numero_control', 'password_actual', 'password_nueva', 'password_confirmar'])
      campo: TextEditingController(),
  };
  final focos = {
    for (final campo in [...camposPerfil, 'password_actual', 'password_nueva', 'password_confirmar'])
      campo: FocusNode(),
  };

  String pestana = 'datos';
  Map<String, dynamic>? perfilActual;
  List<String> erroresDatos = [];
  String avisoDatos = '';
  Set<String> invalidos = {};
  List<String> erroresPassword = [];
  bool guardandoDatos = false;
  bool guardandoPassword = false;

  @override
  void initState() {
    super.initState();
    if (widget.pedidosPassword > 0) {
      pedirCambioPassword();
    }
    cargarPerfil();
  }

  @override
  void didUpdateWidget(Perfil anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.recargas != widget.recargas) {
      cargarPerfil();
    }
    if (anterior.pedidosPassword != widget.pedidosPassword) {
      pedirCambioPassword();
    }
  }

  @override
  void dispose() {
    for (final campo in campos.values) {
      campo.dispose();
    }
    for (final foco in focos.values) {
      foco.dispose();
    }
    super.dispose();
  }

  void pedirCambioPassword() {
    pestana = 'password';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        focos['password_actual']!.requestFocus();
      }
    });
  }

  void mostrarPestana(String nombre) {
    setState(() => pestana = nombre);
  }

  Future<void> cargarPerfil() async {
    widget.ponerEstado('Cargando...');
    try {
      final respuesta = await obtenerPerfil();
      if (!mounted) {
        return;
      }
      await mostrarPerfil(Map<String, dynamic>.from(respuesta['user']));
      widget.ponerEstado('Listo');
    } catch (error) {
      if (mounted) {
        widget.ponerEstado('No se pudo cargar el perfil');
      }
      mostrarErrorApi(error);
    }
  }

  Future<void> mostrarPerfil(Map<String, dynamic> usuario) async {
    setState(() {
      perfilActual = usuario;
      campos['numero_control']!.text = (usuario['numero_control'] ?? '').toString();
      for (final campo in camposPerfil) {
        campos[campo]!.text = (usuario[campo] ?? '').toString();
      }
      erroresDatos = [];
      avisoDatos = '';
      invalidos.removeWhere((campo) => camposPerfil.contains(campo));
    });
    await guardarUsuario(usuario);
    widget.alActualizarUsuario();
  }

  bool mostrarErrores(List<String> errores, List<String> listaInvalidos, bool esPassword) {
    setState(() {
      if (esPassword) {
        erroresPassword = errores;
      } else {
        erroresDatos = errores;
        avisoDatos = '';
      }
      invalidos = listaInvalidos.toSet();
    });
    if (errores.isEmpty) {
      return true;
    }
    focos[listaInvalidos[0]]?.requestFocus();
    return false;
  }

  Future<void> guardarPerfil() async {
    if (perfilActual == null) {
      return;
    }

    final cambios = <String, dynamic>{};
    for (final campo in camposPerfil) {
      final valor = campos[campo]!.text.trim();
      if (valor != (perfilActual![campo] ?? '').toString()) {
        cambios[campo] = valor;
      }
    }

    final errores = <String>[];
    final listaInvalidos = <String>[];

    final nombre = cambios['nombre_completo'];
    if (nombre != null) {
      if (nombre == '') {
        errores.add('El nombre completo no puede quedar vacío.');
        listaInvalidos.add('nombre_completo');
      } else if (!soloLetras.hasMatch(nombre) || nombre.length < 3) {
        errores.add('El nombre solo puede tener letras y espacios (mínimo 3).');
        listaInvalidos.add('nombre_completo');
      }
    }
    if ((cambios['email'] ?? '') != '' && !esCorreoValido(cambios['email'])) {
      errores.add('Escribe un correo válido, por ejemplo nombre@correo.com.');
      listaInvalidos.add('email');
    }
    if ((cambios['telefono'] ?? '') != '' && !RegExp(r'^\d{10}$').hasMatch(cambios['telefono'])) {
      errores.add('El teléfono debe tener 10 dígitos, solo números.');
      listaInvalidos.add('telefono');
    }
    if ((cambios['direccion'] ?? '') != '' && cambios['direccion'].length > 150) {
      errores.add('La dirección puede tener máximo 150 caracteres.');
      listaInvalidos.add('direccion');
    }
    if ((cambios['ciudad'] ?? '') != '' && !soloLetras.hasMatch(cambios['ciudad'])) {
      errores.add('La ciudad solo puede tener letras y espacios.');
      listaInvalidos.add('ciudad');
    }
    if ((cambios['estado'] ?? '') != '' && !soloLetras.hasMatch(cambios['estado'])) {
      errores.add('El estado solo puede tener letras y espacios.');
      listaInvalidos.add('estado');
    }
    if ((cambios['codigo_postal'] ?? '') != '' && !RegExp(r'^\d{5}$').hasMatch(cambios['codigo_postal'])) {
      errores.add('El código postal debe tener 5 dígitos.');
      listaInvalidos.add('codigo_postal');
    }
    if (!mostrarErrores(errores, listaInvalidos, false)) {
      return;
    }
    if (cambios.isEmpty) {
      setState(() => avisoDatos = 'No cambiaste ningún dato.');
      return;
    }

    setState(() => guardandoDatos = true);
    try {
      final respuesta = await actualizarPerfilApi(cambios);
      final usuario = respuesta['user'] != null
          ? Map<String, dynamic>.from(respuesta['user'])
          : {...perfilActual!, ...cambios};
      if (mounted) {
        await mostrarPerfil(usuario);
        widget.ponerEstado(respuesta['message'] ?? '');
      }
      mostrarExito(respuesta['message'] ?? '');
    } catch (error) {
      mostrarErrorApi(error);
    } finally {
      if (mounted) {
        setState(() => guardandoDatos = false);
      }
    }
  }

  void deshacerPerfil() {
    if (perfilActual != null) {
      mostrarPerfil(perfilActual!);
      widget.ponerEstado('Listo');
    }
  }

  Future<void> cambiarPassword() async {
    final actual = campos['password_actual']!.text;
    final nueva = campos['password_nueva']!.text;
    final confirmacion = campos['password_confirmar']!.text;

    final errores = <String>[];
    final listaInvalidos = <String>[];
    if (actual == '') {
      errores.add('Escribe tu contraseña actual.');
      listaInvalidos.add('password_actual');
    }
    final usuario = await leerUsuario();
    final numeroControl = usuario != null ? '${usuario['numero_control']}' : '';
    if (nueva.length < 6) {
      errores.add('La contraseña nueva debe tener al menos 6 caracteres.');
      listaInvalidos.add('password_nueva');
    } else if (actual != '' && nueva == actual) {
      errores.add('La contraseña nueva debe ser diferente a la actual.');
      listaInvalidos.add('password_nueva');
    } else if (nueva == numeroControl) {
      errores.add('La contraseña nueva no puede ser tu número de control.');
      listaInvalidos.add('password_nueva');
    }
    if (nueva != confirmacion) {
      errores.add('La confirmación no coincide con la contraseña nueva.');
      listaInvalidos.add('password_confirmar');
    }
    if (!mounted || !mostrarErrores(errores, listaInvalidos, true)) {
      return;
    }

    setState(() => guardandoPassword = true);
    try {
      final respuesta = await cambiarPasswordApi(actual, nueva);
      if (mounted) {
        campos['password_actual']!.clear();
        campos['password_nueva']!.clear();
        campos['password_confirmar']!.clear();
        widget.ponerEstado(respuesta['message'] ?? '');
      }
      mostrarExito(respuesta['message'] ?? '');
    } catch (error) {
      mostrarErrorApi(error);
    } finally {
      if (mounted) {
        setState(() => guardandoPassword = false);
      }
    }
  }

  Widget campo(
    String nombre,
    String etiqueta, {
    TextInputType? teclado,
    int? maximo,
    bool esPassword = false,
    bool soloLectura = false,
    List<String>? autocompletar,
    VoidCallback? alEnviar,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EtiquetaCampo(etiqueta),
        CampoRetro(
          controlador: campos[nombre]!,
          foco: focos[nombre],
          teclado: teclado,
          maximo: maximo,
          esPassword: esPassword,
          soloLectura: soloLectura,
          autocompletar: autocompletar,
          invalido: invalidos.contains(nombre),
          alCambiar: (_) => setState(() => invalidos.remove(nombre)),
          alEnviar: alEnviar == null ? null : (_) => alEnviar(),
        ),
      ],
    );
  }

  Widget fila(List<Widget> hijos, List<int> proporciones, bool chica) {
    if (chica) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: hijos);
    }
    final elementos = <Widget>[];
    for (var i = 0; i < hijos.length; i++) {
      if (i > 0) {
        elementos.add(const SizedBox(width: 8));
      }
      elementos.add(Expanded(flex: proporciones[i], child: hijos[i]));
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: elementos);
  }

  Widget construirDatos(bool chica) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        fila(
          [
            campo('numero_control', 'Número de control', soloLectura: true),
            campo(
              'nombre_completo',
              'Nombre completo',
              autocompletar: const [AutofillHints.name],
              alEnviar: guardarPerfil,
            ),
          ],
          [1, 1],
          chica,
        ),
        fila(
          [
            campo(
              'email',
              'Correo',
              teclado: TextInputType.emailAddress,
              autocompletar: const [AutofillHints.email],
              alEnviar: guardarPerfil,
            ),
            campo(
              'telefono',
              'Teléfono',
              teclado: TextInputType.phone,
              maximo: 10,
              autocompletar: const [AutofillHints.telephoneNumber],
              alEnviar: guardarPerfil,
            ),
          ],
          [1, 1],
          chica,
        ),
        campo(
          'direccion',
          'Dirección',
          maximo: 150,
          autocompletar: const [AutofillHints.streetAddressLine1],
          alEnviar: guardarPerfil,
        ),
        fila(
          [
            campo('ciudad', 'Ciudad', autocompletar: const [AutofillHints.addressCity], alEnviar: guardarPerfil),
            campo('estado', 'Estado', autocompletar: const [AutofillHints.addressState], alEnviar: guardarPerfil),
            campo(
              'codigo_postal',
              'Código postal',
              teclado: TextInputType.number,
              maximo: 5,
              autocompletar: const [AutofillHints.postalCode],
              alEnviar: guardarPerfil,
            ),
          ],
          [13, 13, 10],
          chica,
        ),
        AvisoCampo(texto: avisoDatos, errores: erroresDatos),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              BotonRetro(texto: 'Deshacer cambios', alPresionar: deshacerPerfil),
              BotonRetro(texto: 'Guardar datos', principal: true, alPresionar: guardandoDatos ? null : guardarPerfil),
            ],
          ),
        ),
      ],
    );
  }

  Widget construirPassword(bool chica) {
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: chica ? double.infinity : 340),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            campo(
              'password_actual',
              'Contraseña actual',
              esPassword: true,
              autocompletar: const [AutofillHints.password],
              alEnviar: cambiarPassword,
            ),
            campo(
              'password_nueva',
              'Contraseña nueva',
              esPassword: true,
              autocompletar: const [AutofillHints.newPassword],
              alEnviar: cambiarPassword,
            ),
            campo(
              'password_confirmar',
              'Confirmar contraseña nueva',
              esPassword: true,
              autocompletar: const [AutofillHints.newPassword],
              alEnviar: cambiarPassword,
            ),
            AvisoCampo(errores: erroresPassword),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Align(
                alignment: Alignment.centerRight,
                child: BotonRetro(
                  texto: 'Cambiar contraseña',
                  principal: true,
                  alPresionar: guardandoPassword ? null : cambiarPassword,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget construirPestana(String nombre, String texto) {
    final activa = pestana == nombre;
    return GestureDetector(
      onTap: () => mostrarPestana(nombre),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          margin: EdgeInsets.only(top: activa ? 0 : 3),
          decoration: const BoxDecoration(
            color: Colores.superficie,
            border: Border(
              top: BorderSide(color: Colores.bordeClaro),
              left: BorderSide(color: Colores.bordeClaro),
              right: BorderSide(color: Colores.bordeOscuro),
            ),
          ),
          child: Container(
            padding: activa ? const EdgeInsets.fromLTRB(17, 5, 17, 9) : const EdgeInsets.fromLTRB(15, 4, 15, 4),
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: Colores.bordeMedio)),
            ),
            child: Text(
              texto,
              style: Letras.pixel(
                peso: activa ? FontWeight.w600 : FontWeight.normal,
                color: activa ? Colores.tituloInicio : Colores.texto,
              ).copyWith(height: 1.2),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chica = MediaQuery.sizeOf(context).width <= 700;

    final panel = Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Colores.bordeClaro),
          left: BorderSide(color: Colores.bordeClaro),
          right: BorderSide(color: Colores.texto),
          bottom: BorderSide(color: Colores.texto),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(13, 7, 12, 12),
        decoration: const BoxDecoration(
          border: Border(
            right: BorderSide(color: Colores.bordeOscuro),
            bottom: BorderSide(color: Colores.bordeOscuro),
          ),
        ),
        child: AutofillGroup(child: pestana == 'datos' ? construirDatos(chica) : construirPassword(chica)),
      ),
    );

    return Stack(
      children: [
        Padding(padding: const EdgeInsets.only(top: 30), child: panel),
        Positioned(
          top: 0,
          left: 2,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [construirPestana('datos', 'Mis datos'), construirPestana('password', 'Contraseña')],
          ),
        ),
      ],
    );
  }
}
