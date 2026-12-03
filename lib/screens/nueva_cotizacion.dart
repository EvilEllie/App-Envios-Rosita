import 'package:flutter/material.dart';

import '../servicios/api.dart';
import '../widgets/boton_retro.dart';
import '../widgets/campo_retro.dart';
import '../widgets/dialogo_retro.dart';
import '../widgets/ticket_desglose.dart';

const opcionesTipo = [
  ['Basico', 'Básico'],
  ['Express', 'Express'],
];

const opcionesRegion = [
  ['Nacional', 'Nacional'],
  ['Internacional', 'Internacional'],
];

const nombresCampos = {'largo': 'El largo', 'alto': 'El alto', 'ancho': 'El ancho'};

Map<String, dynamic> leerFormularioCotizacion(Map<String, TextEditingController> campos, String tipo, String region) {
  final errores = <String>[];
  final invalidos = <String>[];

  for (final campo in ['largo', 'alto', 'ancho']) {
    final texto = campos[campo]!.text.trim();
    final numero = double.tryParse(texto);
    if (texto == '' || numero == null || !numero.isFinite || numero <= 0) {
      errores.add('${nombresCampos[campo]} debe ser un número mayor a 0.');
      invalidos.add(campo);
    }
  }

  if (tipo != 'Express' && tipo != 'Basico') {
    errores.add('Elige un tipo de envío: Express o Básico.');
    invalidos.add('tipo_envio');
  }

  if (region != 'Nacional' && region != 'Internacional') {
    errores.add('Elige una región: Nacional o Internacional.');
    invalidos.add('region_envio');
  }

  final textoPaquetes = campos['numero_paquetes']!.text.trim();
  final paquetes = double.tryParse(textoPaquetes);
  if (textoPaquetes == '' || paquetes == null || paquetes != paquetes.truncateToDouble() || paquetes < 1) {
    errores.add('El número de paquetes debe ser un entero mayor o igual a 1.');
    invalidos.add('numero_paquetes');
  }

  final referencia = campos['referencia']!.text.trim();
  if (referencia.length > 200) {
    errores.add('La referencia puede tener máximo 200 caracteres.');
    invalidos.add('referencia');
  }

  final datos = <String, dynamic>{
    'largo': double.tryParse(campos['largo']!.text.trim()) ?? 0,
    'alto': double.tryParse(campos['alto']!.text.trim()) ?? 0,
    'ancho': double.tryParse(campos['ancho']!.text.trim()) ?? 0,
    'tipo_envio': tipo,
    'region_envio': region,
    'numero_paquetes': paquetes == null || !paquetes.isFinite ? 0 : paquetes.toInt(),
  };
  if (referencia != '') {
    datos['referencia'] = referencia;
  }

  return {'datos': datos, 'errores': errores, 'invalidos': invalidos};
}

Map<String, TextEditingController> crearCamposCotizacion() {
  return {
    'largo': TextEditingController(),
    'alto': TextEditingController(),
    'ancho': TextEditingController(),
    'numero_paquetes': TextEditingController(text: '1'),
    'referencia': TextEditingController(),
  };
}

Map<String, FocusNode> crearFocosCotizacion() {
  return {
    'largo': FocusNode(),
    'alto': FocusNode(),
    'ancho': FocusNode(),
    'numero_paquetes': FocusNode(),
    'referencia': FocusNode(),
  };
}

class CamposCotizacion extends StatelessWidget {
  final Map<String, TextEditingController> campos;
  final Map<String, FocusNode> focos;
  final String tipo;
  final String region;
  final Set<String> invalidos;
  final ValueChanged<String> alCambiarCampo;
  final ValueChanged<String> alCambiarTipo;
  final ValueChanged<String> alCambiarRegion;
  final VoidCallback alEnviar;

  const CamposCotizacion({
    super.key,
    required this.campos,
    required this.focos,
    required this.tipo,
    required this.region,
    required this.invalidos,
    required this.alCambiarCampo,
    required this.alCambiarTipo,
    required this.alCambiarRegion,
    required this.alEnviar,
  });

  Widget campo(String nombre, {bool decimal = true, int? maximo}) {
    return CampoRetro(
      controlador: campos[nombre]!,
      foco: focos[nombre],
      soloNumeros: nombre != 'referencia',
      maximo: maximo,
      invalido: invalidos.contains(nombre),
      teclado: nombre == 'referencia' ? null : TextInputType.numberWithOptions(decimal: decimal),
      alCambiar: (_) => alCambiarCampo(nombre),
      alEnviar: (_) => alEnviar(),
    );
  }

  Widget conEtiqueta(String etiqueta, Widget hijo) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [EtiquetaCampo(etiqueta), hijo]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GrupoCampos(
          titulo: 'Medidas de cada paquete (cm)',
          child: Row(
            children: [
              Expanded(child: conEtiqueta('Largo', campo('largo'))),
              const SizedBox(width: 8),
              Expanded(child: conEtiqueta('Alto', campo('alto'))),
              const SizedBox(width: 8),
              Expanded(child: conEtiqueta('Ancho', campo('ancho'))),
            ],
          ),
        ),
        GrupoCampos(
          titulo: 'Envío',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: conEtiqueta(
                      'Tipo de envío',
                      SelectorRetro(
                        valor: tipo,
                        opciones: opcionesTipo,
                        invalido: invalidos.contains('tipo_envio'),
                        alCambiar: alCambiarTipo,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: conEtiqueta(
                      'Región',
                      SelectorRetro(
                        valor: region,
                        opciones: opcionesRegion,
                        invalido: invalidos.contains('region_envio'),
                        alCambiar: alCambiarRegion,
                      ),
                    ),
                  ),
                ],
              ),
              const EtiquetaCampo('Número de paquetes'),
              Row(
                children: [
                  Expanded(child: campo('numero_paquetes', decimal: false)),
                  const SizedBox(width: 8),
                  const Expanded(child: SizedBox()),
                ],
              ),
              const EtiquetaCampo('Referencia', opcional: '(opcional)'),
              campo('referencia', maximo: 200),
            ],
          ),
        ),
      ],
    );
  }
}

class NuevaCotizacion extends StatefulWidget {
  final ValueChanged<String> ponerEstado;
  final VoidCallback alGuardar;

  const NuevaCotizacion({super.key, required this.ponerEstado, required this.alGuardar});

  @override
  State<NuevaCotizacion> createState() => _NuevaCotizacionState();
}

class _NuevaCotizacionState extends State<NuevaCotizacion> {
  final campos = crearCamposCotizacion();
  final focos = crearFocosCotizacion();
  final llaveResultado = GlobalKey();

  String tipo = 'Basico';
  String region = 'Nacional';
  List<String> errores = [];
  Set<String> invalidos = {};
  Map<String, dynamic>? resultado;
  String tituloResultado = '';
  bool resultadoEsVistaPrevia = false;
  bool ocupado = false;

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

  bool mostrarErroresFormulario(Map<String, dynamic> lectura) {
    final listaErrores = lectura['errores'] as List<String>;
    final listaInvalidos = lectura['invalidos'] as List<String>;
    setState(() {
      errores = listaErrores;
      invalidos = listaInvalidos.toSet();
    });
    if (listaErrores.isEmpty) {
      return true;
    }
    focos[listaInvalidos[0]]?.requestFocus();
    return false;
  }

  void mostrarDesglose(Map<String, dynamic> cotizacion, String titulo) {
    setState(() {
      resultado = cotizacion;
      tituloResultado = titulo;
    });
    if (MediaQuery.sizeOf(context).width <= 700) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final contexto = llaveResultado.currentContext;
        if (contexto != null) {
          Scrollable.ensureVisible(contexto, duration: const Duration(milliseconds: 300));
        }
      });
    }
  }

  void limpiarFormulario() {
    campos['largo']!.clear();
    campos['alto']!.clear();
    campos['ancho']!.clear();
    campos['numero_paquetes']!.text = '1';
    campos['referencia']!.clear();
    tipo = 'Basico';
    region = 'Nacional';
  }

  Future<void> calcularCotizacion() async {
    final lectura = leerFormularioCotizacion(campos, tipo, region);
    if (!mostrarErroresFormulario(lectura)) {
      return;
    }

    setState(() => ocupado = true);
    try {
      final respuesta = await simularCotizacion(lectura['datos']);
      mostrarDesglose(respuesta['simulacion'], 'Vista previa');
      resultadoEsVistaPrevia = true;
      widget.ponerEstado(respuesta['message'] ?? 'Cálculo listo. Todavía no se ha guardado.');
    } catch (error) {
      mostrarErrorApi(error);
    } finally {
      if (mounted) {
        setState(() => ocupado = false);
      }
    }
  }

  Future<void> guardarCotizacion() async {
    final lectura = leerFormularioCotizacion(campos, tipo, region);
    if (!mostrarErroresFormulario(lectura)) {
      return;
    }

    setState(() => ocupado = true);
    try {
      final respuesta = await guardarCotizacionApi(lectura['datos']);
      final cotizacion = respuesta['cotizacion'];
      mostrarDesglose(cotizacion, 'Cotización #${cotizacion['id']}');
      resultadoEsVistaPrevia = false;
      setState(limpiarFormulario);
      widget.ponerEstado(respuesta['message'] ?? '');
      mostrarExito(respuesta['message'] ?? '');
      widget.alGuardar();
    } catch (error) {
      mostrarErrorApi(error);
    } finally {
      if (mounted) {
        setState(() => ocupado = false);
      }
    }
  }

  void alCambiarFormulario(String campo) {
    final borrarVistaPrevia = resultadoEsVistaPrevia;
    setState(() {
      invalidos.remove(campo);
      if (borrarVistaPrevia) {
        resultadoEsVistaPrevia = false;
        resultado = null;
      }
    });
    if (borrarVistaPrevia) {
      widget.ponerEstado('Listo');
    }
  }

  @override
  Widget build(BuildContext context) {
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
          alCambiarCampo: alCambiarFormulario,
          alCambiarTipo: (valor) {
            tipo = valor;
            alCambiarFormulario('tipo_envio');
          },
          alCambiarRegion: (valor) {
            region = valor;
            alCambiarFormulario('region_envio');
          },
          alEnviar: guardarCotizacion,
        ),
        AvisoCampo(errores: errores),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              BotonRetro(texto: 'Calcular', alPresionar: ocupado ? null : calcularCotizacion),
              BotonRetro(texto: 'Guardar cotización', principal: true, alPresionar: ocupado ? null : guardarCotizacion),
            ],
          ),
        ),
      ],
    );

    final panelResultado = Container(
      key: llaveResultado,
      child: resultado == null
          ? ResultadoVacio(chica: chica)
          : TicketDesglose(cotizacion: resultado!, titulo: tituloResultado),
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
