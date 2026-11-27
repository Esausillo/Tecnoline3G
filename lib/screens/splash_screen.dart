import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import 'configuracion_inicial_screen.dart';
import 'home_shell.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  Future<void> _iniciar() async {
    try {
      await Future.wait([
        app.iniciar().then((_) => app.restaurarSesion()),
        Future<void>.delayed(const Duration(milliseconds: 1500)),
      ]);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
      return;
    }
    if (!mounted) return;
    final Widget destino = !app.hayAdmin
        ? const ConfiguracionInicialScreen()
        : (app.usuario != null ? const HomeShell() : const LoginScreen());
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => destino));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Logo(tam: 200),
            const SizedBox(height: 24),
            const Text('TECNOLINE 3G',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 2)),
            const SizedBox(height: 4),
            const Text('Soluciones tecnológicas', style: TextStyle(color: C.tenue)),
            const SizedBox(height: 32),
            if (_error == null)
              const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 3, color: C.primario))
            else ...[
              Text('No se pudo abrir la base de datos:\n$_error',
                  textAlign: TextAlign.center, style: const TextStyle(color: C.rojo)),
              const SizedBox(height: 12),
              Boton('Reintentar', () {
                setState(() => _error = null);
                _iniciar();
              }),
            ],
          ]),
        ),
      ),
    );
  }
}