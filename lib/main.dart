import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'screens/escritorio.dart';
import 'screens/login.dart';
import 'servicios/api.dart';
import 'servicios/sesion.dart';
import 'tema/colores.dart';
import 'widgets/capa_carga.dart';
import 'widgets/dialogo_retro.dart';
import 'widgets/retro.dart';

void main() {
  runApp(const AppRosita());
}

class AppRosita extends StatefulWidget {
  const AppRosita({super.key});

  @override
  State<AppRosita> createState() => _AppRositaState();
}

class _AppRositaState extends State<AppRosita> {
  String pantalla = 'arrancando';
  final llaveEscritorio = GlobalKey<EstadoEscritorio>();

  @override
  void initState() {
    super.initState();
    alCambiarCarga = () {
      if (mounted) {
        setState(() {});
      }
    };
    alExpirarSesion = sesionExpirada;
    for (final ruta in iconosDialogo.values) {
      final cargador = SvgAssetLoader(ruta);
      svg.cache.putIfAbsent(cargador.cacheKey(null), () => cargador.loadBytes(null));
    }
    arrancar();
  }

  Future<void> arrancar() async {
    final token = await leerToken();
    setState(() => pantalla = token != null ? 'escritorio' : 'login');
    try {
      await verificarServidor();
    } catch (error) {
      mostrarErrorApi(error);
    }
  }

  Future<void> sesionExpirada() async {
    await borrarSesion();
    setState(() => pantalla = 'login');
    mostrarAviso('Sesión expirada', 'Tu sesión expiró. Vuelve a iniciar sesión.');
  }

  Future<void> cerrarSesion() async {
    await borrarSesion();
    vaciarRegistro();
    setState(() => pantalla = 'login');
  }

  Widget construirPantalla() {
    if (pantalla == 'login') {
      return PantallaLogin(
        alEntrar: () => setState(() => pantalla = 'escritorio'),
        alPedirCambioPassword: () => llaveEscritorio.currentState?.abrirPerfilEnPassword(),
      );
    }
    if (pantalla == 'escritorio') {
      return Escritorio(key: llaveEscritorio, alCerrarSesion: cerrarSesion);
    }
    return const SizedBox.expand();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paquetería Rosita',
      debugShowCheckedModeBanner: false,
      navigatorKey: llaveNavegador,
      theme: ThemeData(
        splashFactory: NoSplash.splashFactory,
        textSelectionTheme: const TextSelectionThemeData(cursorColor: Colores.texto, selectionColor: Color(0x66FF69B4)),
      ),
      builder: (context, hijo) {
        return Stack(children: [hijo!, if (cargaVisible) const CapaCarga()]);
      },
      home: Material(
        color: Colores.fondoEscritorio,
        child: CustomPaint(
          painter: PintorPatron(),
          child: DefaultTextStyle.merge(
            style: Letras.normal(),
            child: SizedBox.expand(child: construirPantalla()),
          ),
        ),
      ),
    );
  }
}
