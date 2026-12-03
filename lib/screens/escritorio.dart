import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../servicios/sesion.dart';
import '../tema/colores.dart';
import '../widgets/barra_tareas.dart';
import '../widgets/dialogo_retro.dart';
import '../widgets/retro.dart';
import '../widgets/ventana_retro.dart';
import '../servicios/api.dart';
import 'detalle_cotizacion.dart';
import 'editar_cotizacion.dart';
import 'mis_cotizaciones.dart';
import 'nueva_cotizacion.dart';
import 'perfil.dart';
import 'registro.dart';
import 'tarifas.dart';

const datosVentanas = {
  'nueva': {'titulo': 'Nueva cotización', 'icono': 'assets/img/paquete.svg', 'ancho': 760.0},
  'lista': {'titulo': 'Mis cotizaciones', 'icono': 'assets/img/carpeta.svg', 'ancho': 1010.0},
  'detalle': {'titulo': 'Detalle', 'icono': 'assets/img/paquete.svg', 'ancho': 420.0},
  'editar': {'titulo': 'Editar', 'icono': 'assets/img/paquete.svg', 'ancho': 760.0},
  'perfil': {'titulo': 'Mi perfil', 'icono': 'assets/img/perfil.svg', 'ancho': 560.0},
  'tarifas': {'titulo': 'Tarifas', 'icono': 'assets/img/tarifas.svg', 'ancho': 560.0},
  'registro': {'titulo': 'Registro de peticiones', 'icono': 'assets/img/registro.svg', 'ancho': 760.0},
};

const iconosEscritorio = [
  ['nueva', 'Nueva cotización', 'assets/img/paquete.svg'],
  ['lista', 'Mis cotizaciones', 'assets/img/carpeta.svg'],
  ['perfil', 'Mi perfil', 'assets/img/perfil.svg'],
  ['tarifas', 'Tarifas', 'assets/img/tarifas.svg'],
  ['registro', 'Registro', 'assets/img/registro.svg'],
];

class Escritorio extends StatefulWidget {
  final VoidCallback alCerrarSesion;

  const Escritorio({super.key, required this.alCerrarSesion});

  @override
  State<Escritorio> createState() => EstadoEscritorio();
}

class EstadoEscritorio extends State<Escritorio> {
  final titulos = <String, String>{};
  final estados = <String, String>{
    'nueva': 'Listo',
    'lista': 'Listo',
    'editar': 'Listo',
    'perfil': 'Listo',
    'tarifas': 'Listo',
    'registro': '0 peticiones',
  };
  final creadas = <String>[];
  final abiertas = <String>[];
  final minimizadas = <String>{};
  final maximizadas = <String>{};
  final posiciones = <String, Offset>{};
  final tamanos = <String, Size>{};
  final llaves = <String, GlobalKey>{};
  final vecesAbierta = <String, int>{};

  Map<String, dynamic>? cotizacionDetalle;
  Map<String, dynamic>? cotizacionEditando;
  int versionEdicion = 0;
  int pedidosPassword = 0;
  int cambiosRegistro = 0;

  int contadorAperturas = 0;
  bool menuAbierto = false;
  String nombreUsuario = '';
  Size area = Size.zero;
  Offset inicioArrastre = Offset.zero;
  Offset puntoRedimension = Offset.zero;
  Rect inicioRedimension = Rect.zero;
  final llaveInicio = GlobalKey();

  @override
  void initState() {
    super.initState();
    for (final nombre in datosVentanas.keys) {
      titulos[nombre] = datosVentanas[nombre]!['titulo'] as String;
    }
    actualizarNombreMenu();
    alCambiarRegistro = () {
      if (mounted) {
        setState(() => cambiosRegistro = cambiosRegistro + 1);
      }
    };
  }

  @override
  void dispose() {
    alCambiarRegistro = null;
    super.dispose();
  }

  bool esPantallaChica() {
    return MediaQuery.sizeOf(context).width <= 700;
  }

  Future<void> actualizarNombreMenu() async {
    final usuario = await leerUsuario();
    var nombre = '';
    if (usuario != null) {
      nombre = (usuario['nombre_completo'] ?? usuario['numero_control'] ?? '').toString();
    }
    if (mounted) {
      setState(() => nombreUsuario = nombre);
    }
  }

  void ponerEstado(String nombre, String texto) {
    estados[nombre] = texto;
    // Si se llama mientras Flutter está dibujando, se espera al siguiente cuadro.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    } else if (mounted) {
      setState(() {});
    }
  }

  void cambiarTituloVentana(String nombre, String titulo) {
    setState(() => titulos[nombre] = titulo);
  }

  double anchoVentana(String nombre) {
    if (tamanos[nombre] != null) {
      return tamanos[nombre]!.width;
    }
    final ancho = datosVentanas[nombre]!['ancho'] as double;
    return math.min(ancho, area.width - 16);
  }

  void abrirVentana(String nombre) {
    setState(() {
      if (!creadas.contains(nombre)) {
        creadas.add(nombre);
        llaves[nombre] = GlobalKey();
      }
      if (!abiertas.contains(nombre)) {
        abiertas.add(nombre);
        vecesAbierta[nombre] = (vecesAbierta[nombre] ?? 0) + 1;
        posicionarVentana(nombre);
      }
      minimizadas.remove(nombre);
      traerAlFrente(nombre);
    });
  }

  bool ventanaAbierta(String nombre) {
    return abiertas.contains(nombre);
  }

  void posicionarVentana(String nombre) {
    if (esPantallaChica()) {
      return;
    }
    final paso = (contadorAperturas % 6) * 28.0;
    contadorAperturas = contadorAperturas + 1;

    final ancho = anchoVentana(nombre);
    var x = ((area.width - ancho) / 2).roundToDouble() - 70 + paso;
    final y = 30 + paso;
    x = math.max(8, math.min(x, area.width - ancho - 8));
    posiciones[nombre] = Offset(x, y);

    SchedulerBinding.instance.addPostFrameCallback((_) {
      final caja = llaves[nombre]?.currentContext?.findRenderObject() as RenderBox?;
      if (caja == null || !mounted) {
        return;
      }
      final posicion = posiciones[nombre]!;
      final yAjustada = math.max(8.0, math.min(posicion.dy, area.height - caja.size.height - 8));
      if (yAjustada != posicion.dy) {
        setState(() => posiciones[nombre] = Offset(posicion.dx, yAjustada));
      }
    });
  }

  void cerrarVentana(String nombre) {
    setState(() {
      abiertas.remove(nombre);
      minimizadas.remove(nombre);
      maximizadas.remove(nombre);
    });
  }

  void minimizarVentana(String nombre) {
    setState(() => minimizadas.add(nombre));
  }

  void alternarMaximizar(String nombre) {
    if (esPantallaChica()) {
      return;
    }
    setState(() {
      if (maximizadas.contains(nombre)) {
        maximizadas.remove(nombre);
      } else {
        maximizadas.add(nombre);
      }
    });
  }

  void traerAlFrente(String nombre) {
    creadas.remove(nombre);
    creadas.add(nombre);
  }

  void tocarVentana(String nombre) {
    if (creadas.last != nombre) {
      setState(() => traerAlFrente(nombre));
    }
  }

  String? ventanaActiva() {
    for (final nombre in creadas.reversed) {
      if (abiertas.contains(nombre) && !minimizadas.contains(nombre)) {
        return nombre;
      }
    }
    return null;
  }

  void empezarArrastre(String nombre, DragStartDetails detalles) {
    inicioArrastre = detalles.globalPosition - posiciones[nombre]!;
  }

  void arrastrarVentana(String nombre, DragUpdateDetails detalles) {
    final ancho = anchoVentana(nombre);
    final punto = detalles.globalPosition - inicioArrastre;
    final x = math.min(math.max(punto.dx, 80 - ancho), area.width - 80);
    final y = math.min(math.max(punto.dy, 0.0), area.height - 32);
    setState(() => posiciones[nombre] = Offset(x, y));
  }

  void empezarRedimension(String nombre, DragStartDetails detalles) {
    final caja = llaves[nombre]?.currentContext?.findRenderObject() as RenderBox?;
    if (caja == null) {
      return;
    }
    puntoRedimension = detalles.globalPosition;
    inicioRedimension = posiciones[nombre]! & caja.size;
  }

  void redimensionar(String nombre, String lado, DragUpdateDetails detalles) {
    const anchoMinimo = 240.0;
    const altoMinimo = 120.0;
    final dx = detalles.globalPosition.dx - puntoRedimension.dx;
    final dy = detalles.globalPosition.dy - puntoRedimension.dy;

    var izquierda = inicioRedimension.left;
    var arriba = inicioRedimension.top;
    var derecha = inicioRedimension.right;
    var abajo = inicioRedimension.bottom;

    if (lado.contains('izquierda')) {
      izquierda = math.min(izquierda + dx, derecha - anchoMinimo);
    }
    if (lado.contains('derecha')) {
      derecha = math.max(derecha + dx, izquierda + anchoMinimo);
    }
    if (lado.contains('arriba')) {
      arriba = math.min(math.max(arriba + dy, 0.0), abajo - altoMinimo);
    }
    if (lado.contains('abajo')) {
      abajo = math.max(abajo + dy, arriba + altoMinimo);
    }

    setState(() {
      posiciones[nombre] = Offset(izquierda, arriba);
      tamanos[nombre] = Size(derecha - izquierda, abajo - arriba);
    });
  }

  Widget bordeRedimension(
    String nombre,
    String lado,
    MouseCursor cursor, {
    double? left,
    double? top,
    double? right,
    double? bottom,
    double? width,
    double? height,
  }) {
    return Positioned(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      width: width,
      height: height,
      child: MouseRegion(
        cursor: cursor,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (detalles) => empezarRedimension(nombre, detalles),
          onPanUpdate: (detalles) => redimensionar(nombre, lado, detalles),
        ),
      ),
    );
  }

  List<Widget> bordesRedimension(String nombre) {
    const lado = SystemMouseCursors.resizeLeftRight;
    const vertical = SystemMouseCursors.resizeUpDown;
    const diagonal = SystemMouseCursors.resizeUpLeftDownRight;
    const diagonalInversa = SystemMouseCursors.resizeUpRightDownLeft;
    return [
      bordeRedimension(nombre, 'izquierda', lado, left: 0, top: 5, bottom: 10, width: 4),
      bordeRedimension(nombre, 'derecha', lado, right: 0, top: 5, bottom: 10, width: 4),
      bordeRedimension(nombre, 'arriba', vertical, top: 0, left: 5, right: 5, height: 3),
      bordeRedimension(nombre, 'abajo', vertical, bottom: 0, left: 10, right: 10, height: 4),
      bordeRedimension(nombre, 'arriba-izquierda', diagonal, top: 0, left: 0, width: 5, height: 5),
      bordeRedimension(nombre, 'arriba-derecha', diagonalInversa, top: 0, right: 0, width: 5, height: 5),
      bordeRedimension(nombre, 'abajo-izquierda', diagonalInversa, bottom: 0, left: 0, width: 10, height: 10),
      bordeRedimension(nombre, 'abajo-derecha', diagonal, bottom: 0, right: 0, width: 10, height: 10),
    ];
  }

  void tocarTarea(String nombre) {
    final estaAlFrente = ventanaActiva() == nombre;
    if (estaAlFrente) {
      minimizarVentana(nombre);
    } else {
      abrirVentana(nombre);
    }
  }

  void alternarMenuInicio() {
    setState(() => menuAbierto = !menuAbierto);
  }

  void cerrarMenuInicio() {
    if (menuAbierto) {
      setState(() => menuAbierto = false);
    }
  }

  void abrirDesdeMenu(String nombre) {
    cerrarMenuInicio();
    abrirVentana(nombre);
  }

  void abrirPerfilEnPassword() {
    setState(() => pedidosPassword = pedidosPassword + 1);
    abrirVentana('perfil');
  }

  Future<void> cerrarSesion() async {
    cerrarMenuInicio();
    final confirmar = await pedirConfirmacion('Cerrar sesión', '¿Quieres cerrar tu sesión?', 'Cerrar sesión');
    if (!confirmar) {
      return;
    }
    widget.alCerrarSesion();
  }

  void revisarClicFueraDelMenu(PointerDownEvent evento) {
    final caja = llaveInicio.currentContext?.findRenderObject() as RenderBox?;
    if (caja != null) {
      final rectangulo = caja.localToGlobal(Offset.zero) & caja.size;
      if (rectangulo.contains(evento.position)) {
        return;
      }
    }
    cerrarMenuInicio();
  }

  void refrescarListaSiAbierta() {
    if (ventanaAbierta('lista') && mounted) {
      setState(() => vecesAbierta['lista'] = (vecesAbierta['lista'] ?? 0) + 1);
    }
  }

  void cerrarVentanasDeCotizacion(dynamic id) {
    if (cotizacionDetalle != null && '${cotizacionDetalle!['id']}' == '$id' && ventanaAbierta('detalle')) {
      cerrarVentana('detalle');
    }
    if (cotizacionEditando != null && '${cotizacionEditando!['id']}' == '$id' && ventanaAbierta('editar')) {
      cerrarVentana('editar');
    }
  }

  void manejarErrorCotizacion(dynamic error, dynamic id) {
    mostrarErrorApi(error);
    if (mounted && error is Map && error['codigo'] == 404) {
      cerrarVentanasDeCotizacion(id);
      refrescarListaSiAbierta();
    }
  }

  void mostrarDetalle(Map<String, dynamic> cotizacion) {
    setState(() {
      cotizacionDetalle = cotizacion;
      titulos['detalle'] = 'Cotización #${cotizacion['id']}';
    });
  }

  Future<void> verCotizacion(dynamic id) async {
    try {
      final respuesta = await obtenerCotizacion(id);
      if (!mounted) {
        return;
      }
      mostrarDetalle(Map<String, dynamic>.from(respuesta['cotizacion']));
      abrirVentana('detalle');
    } catch (error) {
      manejarErrorCotizacion(error, id);
    }
  }

  Future<void> abrirEdicion(dynamic id) async {
    try {
      final respuesta = await obtenerCotizacion(id);
      if (!mounted) {
        return;
      }
      setState(() {
        cotizacionEditando = Map<String, dynamic>.from(respuesta['cotizacion']);
        versionEdicion = versionEdicion + 1;
        titulos['editar'] = 'Editar cotización #${cotizacionEditando!['id']}';
        estados['editar'] = 'Listo';
      });
      abrirVentana('editar');
    } catch (error) {
      manejarErrorCotizacion(error, id);
    }
  }

  void alGuardarEdicion(Map<String, dynamic> cotizacion) {
    if (!mounted) {
      return;
    }
    cotizacionEditando = cotizacion;
    if (cotizacionDetalle != null && '${cotizacionDetalle!['id']}' == '${cotizacion['id']}') {
      mostrarDetalle(cotizacion);
    }
    refrescarListaSiAbierta();
  }

  Future<void> eliminarCotizacion(dynamic id) async {
    final confirmar = await pedirConfirmacion(
      'Eliminar cotización',
      '¿Seguro que quieres eliminar la cotización #$id? Esta acción no se puede deshacer.',
      'Eliminar',
    );
    if (!confirmar) {
      return;
    }
    try {
      final respuesta = await eliminarCotizacionApi(id);
      if (mounted) {
        cerrarVentanasDeCotizacion(id);
        refrescarListaSiAbierta();
      }
      mostrarExito(respuesta['message'] ?? '');
    } catch (error) {
      manejarErrorCotizacion(error, id);
    }
  }

  Widget contenidoVentana(String nombre) {
    if (nombre == 'nueva') {
      return NuevaCotizacion(ponerEstado: (texto) => ponerEstado('nueva', texto), alGuardar: refrescarListaSiAbierta);
    }
    if (nombre == 'lista') {
      return MisCotizaciones(
        recargas: vecesAbierta['lista'] ?? 0,
        maximizada: maximizadas.contains('lista'),
        ponerEstado: (texto) => ponerEstado('lista', texto),
        alNueva: () => abrirVentana('nueva'),
        alVer: verCotizacion,
        alEditar: abrirEdicion,
        alEliminar: eliminarCotizacion,
      );
    }
    if (nombre == 'detalle') {
      return DetalleCotizacion(
        cotizacion: cotizacionDetalle,
        alEditar: () => abrirEdicion(cotizacionDetalle!['id']),
        alEliminar: () => eliminarCotizacion(cotizacionDetalle!['id']),
      );
    }
    if (nombre == 'editar') {
      return EditarCotizacion(
        cotizacion: cotizacionEditando,
        version: versionEdicion,
        ponerEstado: (texto) => ponerEstado('editar', texto),
        alGuardado: alGuardarEdicion,
        alCancelar: () => cerrarVentana('editar'),
        alError: manejarErrorCotizacion,
      );
    }
    if (nombre == 'perfil') {
      return Perfil(
        recargas: vecesAbierta['perfil'] ?? 0,
        pedidosPassword: pedidosPassword,
        ponerEstado: (texto) => ponerEstado('perfil', texto),
        alActualizarUsuario: actualizarNombreMenu,
      );
    }
    if (nombre == 'tarifas') {
      return Tarifas(recargas: vecesAbierta['tarifas'] ?? 0, ponerEstado: (texto) => ponerEstado('tarifas', texto));
    }
    return Registro(cambios: cambiosRegistro, llena: maximizadas.contains('registro') || esPantallaChica());
  }

  Widget construirVentana(String nombre, bool chica, String? activa) {
    final visible = abiertas.contains(nombre) && !minimizadas.contains(nombre);
    final llena = chica || maximizadas.contains(nombre);
    final posicion = posiciones[nombre] ?? const Offset(8, 8);
    final tamano = llena ? null : tamanos[nombre];

    final ventana = Listener(
      onPointerDown: (_) => tocarVentana(nombre),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          VentanaRetro(
            key: llaves[nombre],
            titulo: titulos[nombre]!,
            icono: datosVentanas[nombre]!['icono'] as String,
            activa: nombre == activa,
            llenar: llena || tamano != null,
            textoEstado: nombre == 'registro' ? textoRegistro() : estados[nombre],
            alMinimizar: () => minimizarVentana(nombre),
            alMaximizar: chica ? null : () => alternarMaximizar(nombre),
            alCerrar: () => cerrarVentana(nombre),
            alEmpezarArrastre: llena ? null : (detalles) => empezarArrastre(nombre, detalles),
            alArrastrar: llena ? null : (detalles) => arrastrarVentana(nombre, detalles),
            alDobleClicTitulo: chica ? null : () => alternarMaximizar(nombre),
            child: contenidoVentana(nombre),
          ),
          if (!llena) ...bordesRedimension(nombre),
        ],
      ),
    );

    return Positioned(
      key: ValueKey(nombre),
      left: llena ? 0 : posicion.dx,
      top: llena ? 0 : posicion.dy,
      right: llena ? 0 : null,
      bottom: llena ? 0 : null,
      width: llena ? null : anchoVentana(nombre),
      height: tamano?.height,
      child: Offstage(
        offstage: !visible,
        child: ConstrainedBox(
          constraints: llena || tamano != null
              ? const BoxConstraints()
              : BoxConstraints(maxHeight: math.max(0, area.height - 16)),
          child: ventana,
        ),
      ),
    );
  }

  Widget construirIconos(bool chica) {
    if (chica) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, restricciones) {
            final ancho = (restricciones.maxWidth - 12) / 3;
            return Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final icono in iconosEscritorio)
                  SizedBox(
                    width: ancho,
                    height: 100,
                    child: IconoEscritorio(texto: icono[1], imagen: icono[2], alTocar: () => abrirVentana(icono[0])),
                  ),
              ],
            );
          },
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        direction: Axis.vertical,
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final icono in iconosEscritorio)
            SizedBox(
              width: 104,
              height: 104,
              child: IconoEscritorio(texto: icono[1], imagen: icono[2], alTocar: () => abrirVentana(icono[0])),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chica = esPantallaChica();
    final activa = ventanaActiva();

    return Stack(
      children: [
        Positioned(
          left: 0,
          top: 0,
          right: 0,
          bottom: 44,
          child: LayoutBuilder(
            builder: (context, restricciones) {
              area = restricciones.biggest;
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned.fill(
                    child: Align(alignment: Alignment.topLeft, child: construirIconos(chica)),
                  ),
                  Positioned(
                    right: chica ? 10 : 14,
                    bottom: chica ? 10 : 14,
                    child: const IgnorePointer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Blinkie(texto: '♥ envíos con amor ♥'),
                          SizedBox(height: 6),
                          Blinkie(texto: '✧ cotiza bonito ✧', estrellas: true),
                        ],
                      ),
                    ),
                  ),
                  for (final nombre in creadas) construirVentana(nombre, chica, activa),
                ],
              );
            },
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: BarraTareas(
            ventanas: abiertas,
            titulos: titulos,
            iconos: {for (final nombre in datosVentanas.keys) nombre: datosVentanas[nombre]!['icono'] as String},
            activa: activa,
            menuAbierto: menuAbierto,
            chica: chica,
            llaveInicio: llaveInicio,
            alTocarInicio: alternarMenuInicio,
            alTocarTarea: (nombre) {
              cerrarMenuInicio();
              tocarTarea(nombre);
            },
          ),
        ),
        if (menuAbierto)
          Positioned.fill(
            child: Listener(behavior: HitTestBehavior.translucent, onPointerDown: revisarClicFueraDelMenu),
          ),
        if (menuAbierto)
          Positioned(
            left: 4,
            bottom: 42,
            child: MenuInicio(nombreUsuario: nombreUsuario, alAbrir: abrirDesdeMenu, alCerrarSesion: cerrarSesion),
          ),
      ],
    );
  }
}

class IconoEscritorio extends StatefulWidget {
  final String texto;
  final String imagen;
  final VoidCallback alTocar;

  const IconoEscritorio({super.key, required this.texto, required this.imagen, required this.alTocar});

  @override
  State<IconoEscritorio> createState() => _IconoEscritorioState();
}

class _IconoEscritorioState extends State<IconoEscritorio> {
  bool encima = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => encima = true),
      onExit: (_) => setState(() => encima = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.alTocar,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 50,
                  height: 50,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 2,
                        top: 2,
                        child: SvgPicture.asset(
                          widget.imagen,
                          width: 48,
                          height: 48,
                          colorFilter: const ColorFilter.mode(Colores.sombraVentana, BlendMode.srcIn),
                        ),
                      ),
                      SvgPicture.asset(widget.imagen, width: 48, height: 48),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  color: encima ? Colores.tituloInicio : Colores.fondoEtiquetaIcono,
                  child: Text(
                    widget.texto,
                    textAlign: TextAlign.center,
                    style: Letras.normal(tamano: 14, color: encima ? Colores.bordeClaro : Colores.texto, alto: 1.2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Blinkie extends StatefulWidget {
  final String texto;
  final bool estrellas;

  const Blinkie({super.key, required this.texto, this.estrellas = false});

  @override
  State<Blinkie> createState() => _BlinkieState();
}

class _BlinkieState extends State<Blinkie> {
  late bool brillando;
  Timer? temporizador;

  @override
  void initState() {
    super.initState();
    brillando = widget.estrellas;
    temporizador = Timer.periodic(const Duration(milliseconds: 600), (_) {
      setState(() => brillando = !brillando);
    });
  }

  @override
  void dispose() {
    temporizador?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estilo =
        Letras.consola(
          tamano: 18,
          alto: 1,
          color: widget.estrellas ? Colores.tituloInicio : Colores.bordeClaro,
        ).copyWith(
          shadows: [
            Shadow(offset: const Offset(1, 1), color: widget.estrellas ? Colores.bordeClaro : Colores.tituloInicio),
          ],
        );

    Widget blinkie = Container(
      height: 22,
      decoration: BoxDecoration(
        border: Border.all(color: Colores.texto),
        boxShadow: const [BoxShadow(color: Colores.sombraBlinkie, offset: Offset(2, 2))],
      ),
      child: CustomPaint(
        painter: widget.estrellas
            ? PintorRayas(color1: Colores.rosaMuyClaro, color2: Colores.rayaEstrellas, ancho: 5, angulo: 45)
            : PintorRayas(color1: Colores.acento, color2: Colores.tituloFin, ancho: 6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Center(widthFactor: 1, child: Text(widget.texto, style: estilo)),
        ),
      ),
    );

    if (brillando) {
      blinkie = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          1.4215,
          -0.2467,
          -0.0248,
          0,
          0,
          -0.0735,
          1.2483,
          -0.0248,
          0,
          0,
          -0.0735,
          -0.2467,
          1.4702,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: blinkie,
      );
    }
    return blinkie;
  }
}
