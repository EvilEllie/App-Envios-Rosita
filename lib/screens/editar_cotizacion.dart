import 'package:flutter/material.dart';

import '../servicios/api.dart';
import '../servicios/formato.dart';
import '../widgets/boton_retro.dart';
import '../widgets/campo_retro.dart';
import '../widgets/dialogo_retro.dart';
import '../widgets/ticket_desglose.dart';
import 'nueva_cotizacion.dart';

Map<String, dynamic> obtenerCambios(Map original, Map<String, dynamic> datos, String referenciaNueva) {
  final cambios = <String, dynamic>{};
  for (final campo in ['largo', 'alto', 'ancho', 'numero_paquetes']) {
    if (aNumero(original[campo]) != datos[campo]) {
      cambios[campo] = datos[campo];
    }
  }
  if (normalizarTipo(original['tipo_envio']) != datos['tipo_envio']) {
    cambios['tipo_envio'] = datos['tipo_envio'];
  }
  if (original['region_envio'] != datos['region_envio']) {
    cambios['region_envio'] = datos['region_envio'];
  }
  if ((original['referencia'] ?? '') != referenciaNueva) {
    cambios['referencia'] = referenciaNueva;
  }
  return cambios;
}

class EditarCotizacion extends StatefulWidget {
  final Map<String, dynamic>? cotizacion;
  final int version;
  final ValueChanged<String> ponerEstado;
  final ValueChanged<Map<String, dynamic>> alGuardado;
  final VoidCallback alCancelar;
  final void Function(dynamic error, dynamic id) alError;

  const EditarCotizacion({
    super.key,
    required this.cotizacion,
    required this.version,
    required this.ponerEstado,
    required this.alGuardado,
    required this.alCancelar,
    required this.alError,
  });

  @override
  State<EditarCotizacion> createState() => _EditarCotizacionState();
}

class _EditarCotizacionState extends State<EditarCotizacion> {
  final campos = crearCamposCotizacion();
  final focos = crearFocosCotizacion();
  final llaveResultado = GlobalKey();

  Map<String, dynamic>? cotizacionEditando;
  String tipo = 'Basico';
  String region = 'Nacional';
  List<String> errores = [];
  String aviso = '';
  Set<String> invalidos = {};
  String tituloResultado = 'Antes de editar';
  bool ocupado = false;

  @override
  void initState() {
    super.initState();
    empezarEdicion();
  }

  @override
  void didUpdateWidget(EditarCotizacion anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.version != widget.version) {
      empezarEdicion();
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

  void empezarEdicion() {
    if (widget.cotizacion == null) {
      return;
    }
    llenarFormularioEdicion(widget.cotizacion!);
    tituloResultado = 'Antes de editar';
  }

  void llenarFormularioEdicion(Map<String, dynamic> cotizacion) {
    cotizacionEditando = cotizacion;
    campos['largo']!.text = numeroATexto(cotizacion['largo']);
    campos['alto']!.text = numeroATexto(cotizacion['alto']);
    campos['ancho']!.text = numeroATexto(cotizacion['ancho']);
    campos['numero_paquetes']!.text = numeroATexto(cotizacion['numero_paquetes']);
    campos['referencia']!.text = (cotizacion['referencia'] ?? '').toString();
    tipo = normalizarTipo(cotizacion['tipo_envio']);
    region = (cotizacion['region_envio'] ?? 'Nacional').toString();
    errores = [];
    aviso = '';
    invalidos = {};
  }

  void mostrarDesglose() {
    if (MediaQuery.sizeOf(context).width <= 700) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final contexto = llaveResultado.currentContext;
        if (contexto != null) {
          Scrollable.ensureVisible(contexto, duration: const Duration(milliseconds: 300));
        }
      });
    }
  }

  Future<void> guardarEdicion() async {
    final lectura = leerFormularioCotizacion(campos, tipo, region);
    final listaErrores = lectura['errores'] as List<String>;
    final listaInvalidos = lectura['invalidos'] as List<String>;
    setState(() {
      errores = listaErrores;
      invalidos = listaInvalidos.toSet();
      aviso = '';
    });
    if (listaErrores.isNotEmpty) {
      focos[listaInvalidos[0]]?.requestFocus();
      return;
    }

    final id = cotizacionEditando!['id'];
    final referenciaNueva = campos['referencia']!.text.trim();
    final cambios = obtenerCambios(cotizacionEditando!, lectura['datos'], referenciaNueva);
    if (cambios.isEmpty) {
      setState(() => aviso = 'No cambiaste ningún dato.');
      return;
    }

    setState(() => ocupado = true);
    try {
      final respuesta = await editarCotizacionApi(id, cambios);
      final cotizacion = Map<String, dynamic>.from(respuesta['cotizacion']);
      if (mounted) {
        setState(() {
          llenarFormularioEdicion(cotizacion);
          tituloResultado = 'Cotización #$id actualizada';
        });
        mostrarDesglose();
      }
      widget.ponerEstado(respuesta['message'] ?? '');
      widget.alGuardado(cotizacion);
      mostrarExito('${respuesta['message'] ?? ''} Nuevo total: ${formatearDinero(cotizacion['total'])}');
    } catch (error) {
      widget.alError(error, id);
    } finally {
      if (mounted) {
        setState(() => ocupado = false);
      }
    }
  }

  void alCambiarCampo(String campo) {
    setState(() => invalidos.remove(campo));
  }

  @override
  Widget build(BuildContext context) {
    if (cotizacionEditando == null) {
      return const SizedBox();
    }
    final chica = MediaQuery.sizeOf(context).width <= 700;

    final formulario = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CamposCotizacion(
          campos: campos,
          focos: focos,
          tipo: tipo,
          region: region,
          invalidos: invalidos,
          alCambiarCampo: alCambiarCampo,
          alCambiarTipo: (valor) {
            tipo = valor;
            alCambiarCampo('tipo_envio');
          },
          alCambiarRegion: (valor) {
            region = valor;
            alCambiarCampo('region_envio');
          },
          alEnviar: guardarEdicion,
        ),
        AvisoCampo(texto: aviso, errores: errores),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              BotonRetro(texto: 'Cancelar', alPresionar: ocupado ? null : widget.alCancelar),
              BotonRetro(texto: 'Guardar cambios', principal: true, alPresionar: ocupado ? null : guardarEdicion),
            ],
          ),
        ),
      ],
    );

    final panelResultado = Container(
      key: llaveResultado,
      child: TicketDesglose(cotizacion: cotizacionEditando!, titulo: tituloResultado),
    );

    if (chica) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [formulario, const SizedBox(height: 16), panelResultado],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: formulario),
        const SizedBox(width: 16),
        Expanded(child: panelResultado),
      ],
    );
  }
}
