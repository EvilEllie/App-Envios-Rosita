import 'dart:convert';

import 'package:flutter/material.dart';

import '../servicios/api.dart';
import '../servicios/formato.dart';
import '../tema/colores.dart';
import '../widgets/dialogo_retro.dart';
import '../widgets/retro.dart';

const etiquetasTarifas = {
  'costo_base_servicio': {'nombre': 'Costo base del servicio', 'tipo': 'dinero'},
  'costo_por_kg_volumetrico': {'nombre': 'Costo por kg volumétrico', 'tipo': 'dinero-kg'},
  'costo_extra_express': {'nombre': 'Extra por envío Express', 'tipo': 'dinero'},
  'costo_extra_internacional': {'nombre': 'Extra por envío Internacional', 'tipo': 'dinero'},
  'iva_porcentaje': {'nombre': 'IVA', 'tipo': 'porcentaje'},
  'factor_volumetrico': {'nombre': 'Factor volumétrico', 'tipo': 'factor'},
};

String formatearTarifa(dynamic valor, String tipo) {
  if (tipo == 'dinero') {
    return formatearDinero(valor);
  }
  if (tipo == 'dinero-kg') {
    return '${formatearDinero(valor)} / kg';
  }
  if (tipo == 'porcentaje') {
    return '${formatearNumero(valor)}%';
  }
  if (tipo == 'factor') {
    return '÷ ${formatearNumero(valor)}';
  }
  if (valor is num) {
    return formatearNumero(valor);
  }
  return valor is Map || valor is List ? jsonEncode(valor) : '$valor';
}

String nombreLegible(String clave) {
  final texto = clave.replaceAll('_', ' ');
  if (texto.isEmpty) {
    return texto;
  }
  return texto[0].toUpperCase() + texto.substring(1);
}

class Tarifas extends StatefulWidget {
  final int recargas;
  final ValueChanged<String> ponerEstado;

  const Tarifas({super.key, required this.recargas, required this.ponerEstado});

  @override
  State<Tarifas> createState() => _TarifasState();
}

class _TarifasState extends State<Tarifas> {
  dynamic tarifas;
  bool cargadas = false;

  @override
  void initState() {
    super.initState();
    cargarTarifas();
  }

  @override
  void didUpdateWidget(Tarifas anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.recargas != widget.recargas) {
      cargarTarifas();
    }
  }

  Future<void> cargarTarifas() async {
    widget.ponerEstado('Cargando...');
    try {
      final respuesta = await obtenerTarifas();
      if (!mounted) {
        return;
      }
      setState(() {
        tarifas = respuesta['tarifas'];
        cargadas = true;
      });
      widget.ponerEstado('Tarifas vigentes');
    } catch (error) {
      if (mounted) {
        widget.ponerEstado('No se pudieron cargar las tarifas');
      }
      mostrarErrorApi(error);
    }
  }

  Widget tarjeta(String clave) {
    final datos = etiquetasTarifas[clave];
    final nombre = datos != null ? datos['nombre']! : nombreLegible(clave);
    final tipo = datos != null ? datos['tipo']! : '';
    final valor = tarifas[clave];

    String? nota;
    if (tipo == 'factor') {
      nota = 'Peso volumétrico = largo × alto × ancho ÷ ${formatearNumero(valor)}';
    }
    if (tipo == 'porcentaje') {
      nota = 'Sobre el subtotal';
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colores.bordeClaro,
        boxShadow: [BoxShadow(color: Colores.sombraTarjeta, offset: Offset(2, 2))],
      ),
      child: Biselado(
        arribaFuera: Colores.bordeClaro,
        abajoFuera: Colores.bordeOscuro,
        arribaDentro: Colores.bordeClaro,
        abajoDentro: Colores.bordeMedio,
        relleno: const EdgeInsets.fromLTRB(9, 10, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.only(top: 4, right: 10),
              decoration: BoxDecoration(
                color: Colores.superficie,
                shape: BoxShape.circle,
                border: Border.all(color: Colores.bordeOscuro, width: 1),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nombre, style: Letras.normal(tamano: 14)),
                  const SizedBox(height: 4),
                  Text(formatearTarifa(valor, tipo), style: Letras.numeros(tamano: 22)),
                  if (nota != null) ...[
                    const SizedBox(height: 4),
                    Text(nota, style: Letras.normal(tamano: 13, color: Colores.textoSuave)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!cargadas) {
      return const SizedBox();
    }
    if (tarifas is! Map) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: const BoxDecoration(
          color: Colores.rosaMuyClaro,
          border: Border(left: BorderSide(color: Colores.acento, width: 3)),
        ),
        child: Text(const JsonEncoder.withIndent('  ').convert(tarifas), style: Letras.consola(tamano: 17)),
      );
    }

    final chica = MediaQuery.sizeOf(context).width <= 700;
    final claves = (tarifas as Map).keys.map((clave) => '$clave').toList();
    final filas = <Widget>[];
    final porFila = chica ? 1 : 2;
    for (var i = 0; i < claves.length; i = i + porFila) {
      final elementos = <Widget>[];
      for (var j = 0; j < porFila; j++) {
        if (j > 0) {
          elementos.add(const SizedBox(width: 10));
        }
        elementos.add(Expanded(child: i + j < claves.length ? tarjeta(claves[i + j]) : const SizedBox()));
      }
      if (i > 0) {
        filas.add(const SizedBox(height: 10));
      }
      filas.add(
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: elementos),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: filas);
  }
}
