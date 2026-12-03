import 'package:flutter/material.dart';

import '../widgets/boton_retro.dart';
import '../widgets/ticket_desglose.dart';

class DetalleCotizacion extends StatelessWidget {
  final Map<String, dynamic>? cotizacion;
  final VoidCallback alEditar;
  final VoidCallback alEliminar;

  const DetalleCotizacion({super.key, required this.cotizacion, required this.alEditar, required this.alEliminar});

  @override
  Widget build(BuildContext context) {
    if (cotizacion == null) {
      return const SizedBox();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: TicketDesglose(cotizacion: cotizacion!, titulo: 'Cotización #${cotizacion!['id']}'),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              BotonRetro(texto: 'Editar', alPresionar: alEditar),
              BotonRetro(texto: 'Eliminar', alPresionar: alEliminar),
            ],
          ),
        ),
      ],
    );
  }
}
