import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import 'consulta_folio_screen.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _correo = TextEditingController();
  final _pass = TextEditingController();
  String? _eCorreo, _ePass;
  static final _rx = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  void _entrar() {
    final correo = _correo.text.trim();
    setState(() {
      _eCorreo = correo.isEmpty
          ? 'Escribe tu correo'
          : !_rx.hasMatch(correo)
              ? 'Correo no válido'
              : null;
      _ePass = _pass.text.isEmpty
          ? 'Escribe tu contraseña'
          : _pass.text.length < 6
              ? 'Mínimo 6 caracteres'
              : null;
    });
    if (_eCorreo != null || _ePass != null) return;

    final err = app.login(correo, _pass.text);
    if (err != null) {
      setState(() {
        if (err.startsWith('Correo')) {
          _eCorreo = err;
        } else {
          _ePass = err;
        }
      });
      return;
    }
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  // Atajo de demo: toca para rellenar. Bórralo cuando termines de probar.
  Widget _demo(String rol, String c, String p) => Tarjeta(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        onTap: () => setState(() {
          _correo.text = c;
          _pass.text = p;
          _eCorreo = _ePass = null;
        }),
        child: Row(children: [
          Expanded(child: Text(c, style: const TextStyle(fontSize: 13, color: C.tenue))),
          Text(rol, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          children: [
            const Center(child: Logo(tam: 230)),
            const SizedBox(height: 28),
            Campo('Correo', _correo,
                hint: 'correo@ejemplo.com',
                tipo: TextInputType.emailAddress,
                error: _eCorreo),
            Campo('Contraseña', _pass, obscure: true, error: _ePass),
            const SizedBox(height: 8),
            Boton('Entrar al taller', _entrar),
            const SizedBox(height: 14),
            const Center(child: Text('¿Eres cliente?', style: TextStyle(color: C.tenue))),
            const SizedBox(height: 12),
            Boton(
              'Consultar mi reparación con folio',
              () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ConsultaFolioScreen())),
              secundario: true,
            ),
            const SizedBox(height: 18),
            const Center(
                child: Text('Cuentas de prueba (toca para rellenar)',
                    style: TextStyle(color: C.tenue, fontSize: 12))),
            const SizedBox(height: 8),
            _demo('Admin', 'admin@tecnoline.com', 'admin123'),
            _demo('Técnico', 'carlos@tecnoline.com', 'tecnico123'),
            _demo('Cliente', 'ana@correo.com', 'cliente123'),
          ],
        ),
      ),
    );
  }
}