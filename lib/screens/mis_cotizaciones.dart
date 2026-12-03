import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../servicios/api.dart';
import '../servicios/formato.dart';
import '../tema/colores.dart';
import '../widgets/boton_retro.dart';
import '../widgets/dialogo_retro.dart';
import '../widgets/retro.dart';

const encabezadosTabla = ['ID', 'Fecha', 'Referencia', 'Tipo', 'Región', 'Paquetes', 'Total', 'Acciones'];
const alturaEncabezado = 28.0;

class MisCotizaciones extends StatefulWidget {
  final int recargas;
  final bool maximizada;
  final ValueChanged<String> ponerEstado;
  final VoidCallback alNueva;
  final ValueChanged<dynamic> alVer;
  final ValueChanged<dynamic> alEditar;
  final ValueChanged<dynamic> alEliminar;

  const MisCotizaciones({
    super.key,
    required this.recargas,
    required this.maximizada,
    required this.ponerEstado,
    required this.alNueva,
    required this.alVer,
    required this.alEditar,
    required this.alEliminar,
  });

  @override
  State<MisCotizaciones> createState() => _MisCotizacionesState();
}

class _MisCotizacionesState extends State<MisCotizaciones> {
  List<dynamic> cotizaciones = [];
  bool cargada = false;
  int? filaEncima;

  @override
  void initState() {
    super.initState();
    cargarCotizaciones();
  }

  @override
  void didUpdateWidget(MisCotizaciones anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.recargas != widget.recargas) {
      cargarCotizaciones();
    }
  }

  Future<void> cargarCotizaciones() async {
    widget.ponerEstado('Cargando...');
    try {
      final respuesta = await listarCotizaciones();
      final lista = List<dynamic>.from(respuesta['cotizaciones'] ?? []);
      lista.sort((a, b) => aNumero(b['id']).compareTo(aNumero(a['id'])));
      if (!mounted) {
        return;
      }
      setState(() {
        cotizaciones = lista;
        cargada = true;
      });
      final total = respuesta['total_registros'] ?? lista.length;
      widget.ponerEstado(total == 1 ? '1 cotización' : '$total cotizaciones');
    } catch (error) {
      if (mounted) {
        widget.ponerEstado('No se pudo cargar la lista');
      }
      mostrarErrorApi(error);
    }
  }

  List<String> textosFila(Map cotizacion) {
    return [
      '#${numeroATexto(cotizacion['id'])}',
      formatearFechaCorta(cotizacion['created_at']),
      (cotizacion['referencia'] ?? '').toString(),
      nombreTipoEnvio(cotizacion['tipo_envio']),
      '${cotizacion['region_envio']}',
      numeroATexto(cotizacion['numero_paquetes']),
      formatearDinero(cotizacion['total']),
    ];
  }

  Widget botonesAcciones(Map cotizacion) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BotonRetro(texto: 'Ver', chico: true, alPresionar: () => widget.alVer(cotizacion['id'])),
        const SizedBox(width: 4),
        BotonRetro(texto: 'Editar', chico: true, alPresionar: () => widget.alEditar(cotizacion['id'])),
        const SizedBox(width: 4),
        BotonRetro(texto: 'Eliminar', chico: true, alPresionar: () => widget.alEliminar(cotizacion['id'])),
      ],
    );
  }

  Widget celdaEncabezado(String texto, bool numero) {
    return Container(
      height: alturaEncabezado,
      color: Colores.superficie,
      child: Biselado(
        arribaFuera: Colores.bordeClaro,
        abajoFuera: Colores.bordeOscuro,
        arribaDentro: Colores.superficie,
        abajoDentro: Colores.bordeMedio,
        relleno: const EdgeInsets.symmetric(horizontal: 6),
        child: Align(
          alignment: numero ? Alignment.centerRight : Alignment.centerLeft,
          child: Text(texto, softWrap: false, style: Letras.pixel(tamano: 14, peso: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget celda(int indice, Widget hijo, {bool numero = false}) {
    return MouseRegion(
      onEnter: (_) => setState(() => filaEncima = indice),
      onExit: (_) => setState(() => filaEncima = null),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        alignment: numero ? Alignment.centerRight : Alignment.centerLeft,
        child: hijo,
      ),
    );
  }

  Widget construirTabla() {
    final estilo = Letras.normal(tamano: 14, alto: 1.3);
    final filas = <TableRow>[
      TableRow(
        children: [
          for (var i = 0; i < encabezadosTabla.length; i++) celdaEncabezado(encabezadosTabla[i], i == 5 || i == 6),
        ],
      ),
    ];

    for (var i = 0; i < cotizaciones.length; i++) {
      final cotizacion = cotizaciones[i] as Map;
      final textos = textosFila(cotizacion);
      var fondo = i % 2 == 1 ? Colores.filaPar : Colores.bordeClaro;
      if (filaEncima == i) {
        fondo = Colores.filaEncima;
      }
      final referencia = textos[2];

      filas.add(
        TableRow(
          decoration: BoxDecoration(
            color: fondo,
            border: const Border(bottom: BorderSide(color: Colores.lineaTabla)),
          ),
          children: [
            celda(i, Text(textos[0], softWrap: false, style: estilo)),
            celda(i, Text(textos[1], softWrap: false, style: estilo)),
            celda(
              i,
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 164),
                child: Tooltip(
                  message: referencia,
                  child: Text(
                    referencia == '' ? '—' : referencia,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: referencia == '' ? estilo.copyWith(color: Colores.sinDato) : estilo,
                  ),
                ),
              ),
            ),
            celda(i, Text(textos[3], softWrap: false, style: estilo)),
            celda(i, Text(textos[4], softWrap: false, style: estilo)),
            celda(i, Text(textos[5], softWrap: false, style: estilo), numero: true),
            celda(
              i,
              Text(
                textos[6],
                softWrap: false,
                style: estilo.copyWith(fontWeight: FontWeight.bold, color: Colores.tituloInicio),
              ),
              numero: true,
            ),
            celda(i, botonesAcciones(cotizacion)),
          ],
        ),
      );
    }

    return IntrinsicWidth(
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        columnWidths: const {2: IntrinsicColumnWidth(flex: 1)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: filas,
      ),
    );
  }

  Widget construirTarjetas() {
    final estilo = Letras.normal(tamano: 14, alto: 1.3);
    final negrita = estilo.copyWith(fontWeight: FontWeight.bold);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final cotizacion in cotizaciones)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Biselado(
              arribaFuera: Colores.bordeClaro,
              abajoFuera: Colores.bordeOscuro,
              arribaDentro: Colores.bordeClaro,
              abajoDentro: Colores.bordeMedio,
              fondo: Colores.bordeClaro,
              relleno: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < 7; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(encabezadosTabla[i], style: negrita),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              i == 2 && textosFila(cotizacion)[2] == '' ? '—' : textosFila(cotizacion)[i],
                              textAlign: TextAlign.right,
                              style: i == 6
                                  ? negrita.copyWith(color: Colores.tituloInicio)
                                  : (i == 2 && textosFila(cotizacion)[2] == ''
                                        ? estilo.copyWith(color: Colores.sinDato)
                                        : estilo),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                    child: Align(alignment: Alignment.centerRight, child: botonesAcciones(cotizacion)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget construirListaVacia() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
      child: Column(
        children: [
          Flotar(child: SvgPicture.asset('assets/img/carpeta.svg', width: 72, height: 72)),
          const SizedBox(height: 10),
          TextoBrillo(
            texto: 'Tu carpeta está vacía',
            estilo: Letras.pixel(tamano: 22, peso: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          BotonRetro(texto: 'Hacer mi primera cotización', principal: true, alPresionar: widget.alNueva),
        ],
      ),
    );
  }

  Widget construirContenedorTabla() {
    final tabla = construirTabla();
    return LayoutBuilder(
      builder: (context, restricciones) {
        final anchoTabla = restricciones.maxWidth - 6;
        final contenido = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: anchoTabla),
            child: widget.maximizada
                ? tabla
                : Stack(
                    fit: StackFit.passthrough,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 414),
                        child: SingleChildScrollView(child: tabla),
                      ),
                      // Copia del encabezado encima para que no se vaya al bajar, como el sticky de la web.
                      Positioned(
                        left: 0,
                        top: 0,
                        right: 0,
                        height: alturaEncabezado,
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.topLeft,
                            maxHeight: double.infinity,
                            child: IgnorePointer(child: construirTabla()),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
        return Hundido(relleno: const EdgeInsets.all(1), child: contenido);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final chica = MediaQuery.sizeOf(context).width <= 700;

    Widget contenido;
    if (cargada && cotizaciones.isEmpty) {
      contenido = construirListaVacia();
    } else if (chica) {
      contenido = construirTarjetas();
    } else {
      contenido = construirContenedorTabla();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              BotonRetro(texto: 'Actualizar', alPresionar: cargarCotizaciones),
              BotonRetro(texto: 'Nueva cotización', alPresionar: widget.alNueva),
            ],
          ),
        ),
        contenido,
      ],
    );
  }
}
