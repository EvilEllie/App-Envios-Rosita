const meses = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

const mesesCortos = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

const diasSemana = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];

double aNumero(dynamic valor) {
  if (valor is num) {
    return valor.toDouble();
  }
  return double.tryParse('$valor') ?? 0;
}

String agregarComas(String entero) {
  var signo = '';
  if (entero.startsWith('-')) {
    signo = '-';
    entero = entero.substring(1);
  }
  var resultado = '';
  for (var i = 0; i < entero.length; i++) {
    if (i > 0 && (entero.length - i) % 3 == 0) {
      resultado = '$resultado,';
    }
    resultado = resultado + entero[i];
  }
  return signo + resultado;
}

String formatearDinero(dynamic valor) {
  final partes = aNumero(valor).toStringAsFixed(2).split('.');
  return '\$${agregarComas(partes[0])}.${partes[1]} MXN';
}

String formatearNumero(dynamic valor) {
  var texto = aNumero(valor).toStringAsFixed(3);
  while (texto.endsWith('0')) {
    texto = texto.substring(0, texto.length - 1);
  }
  if (texto.endsWith('.')) {
    texto = texto.substring(0, texto.length - 1);
  }
  final partes = texto.split('.');
  if (partes.length == 2) {
    return '${agregarComas(partes[0])}.${partes[1]}';
  }
  return agregarComas(partes[0]);
}

String dosDigitos(int numero) {
  return numero.toString().padLeft(2, '0');
}

String formatearHora(DateTime fecha, {bool conSegundos = false}) {
  var hora = fecha.hour % 12;
  if (hora == 0) {
    hora = 12;
  }
  final periodo = fecha.hour < 12 ? 'a.m.' : 'p.m.';
  var texto = '${dosDigitos(hora)}:${dosDigitos(fecha.minute)}';
  if (conSegundos) {
    texto = '$texto:${dosDigitos(fecha.second)}';
  }
  return '$texto $periodo';
}

DateTime? convertirFecha(dynamic texto) {
  if (texto == null || texto == '') {
    return null;
  }
  final fecha = DateTime.tryParse('${texto.toString().replaceFirst(' ', 'T')}Z');
  return fecha?.toLocal();
}

String formatearFecha(dynamic texto) {
  final fecha = convertirFecha(texto);
  if (fecha == null) {
    return texto == null ? '' : '$texto';
  }
  return '${fecha.day} de ${meses[fecha.month - 1]} de ${fecha.year} a las ${formatearHora(fecha)}';
}

String formatearFechaCorta(dynamic texto) {
  final fecha = convertirFecha(texto);
  if (fecha == null) {
    return texto == null ? '' : '$texto';
  }
  return '${fecha.day} ${mesesCortos[fecha.month - 1]} ${fecha.year}, ${formatearHora(fecha)}';
}

String formatearFechaLarga(DateTime fecha) {
  return '${diasSemana[fecha.weekday - 1]}, ${fecha.day} de ${meses[fecha.month - 1]} de ${fecha.year}';
}

String normalizarTipo(dynamic tipo) {
  final texto = (tipo ?? '').toString().toLowerCase();
  if (texto == 'basico' || texto == 'básico') {
    return 'Basico';
  }
  if (texto == 'express') {
    return 'Express';
  }
  return (tipo ?? '').toString();
}

String nombreTipoEnvio(dynamic tipo) {
  return normalizarTipo(tipo) == 'Basico' ? 'Básico' : (tipo ?? '').toString();
}

String numeroATexto(dynamic valor) {
  if (valor is num && valor == valor.truncate()) {
    return valor.toInt().toString();
  }
  return valor == null ? '' : '$valor';
}
