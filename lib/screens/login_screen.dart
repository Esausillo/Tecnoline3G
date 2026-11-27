import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import 'consulta_folio_screen.dart';
import 'home_shell.dart';
import 'registro_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _id = TextEditingController();
  final _pass = TextEditingController();
  String? _eId, _ePass;

  void _entrar() {
    final id = _id.text.trim();
    setState(() {
      _eId = id.isEmpty ? 'Escribe tu correo o usuario' : null;
      _ePass = _pass.text.isEmpty ? 'Escribe tu contraseña' : null;
    });
    if (_eId != null || _ePass != null) return;

    final err = app.login(id, _pass.text);
    if (err != null) {
      setState(() {
        if (err.contains('registrado') || err.contains('desactivada')) {
          _eId = err;
        } else {
          _ePass = err;
        }
      });
      return;
    }
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  Future<void> _recuperar() async {
    final v = await dialogoCampos(context, 'Recuperar acceso', ['Correo o usuario']);
    if (!mounted || v == null || v[0].isEmpty) return;
    app.solicitarRecuperacion(v[0]);
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: C.tarjeta,
        title: const Text('Solicitud enviada'),
        content: const Text(
            'Si la cuenta existe, el taller recibió tu solicitud. Pide al administrador que te genere una contraseña temporal y cámbiala desde tu perfil.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Entendido'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          children: [
            const Center(child: Logo(tam: 200)),
            const SizedBox(height: 24),
            Campo('Correo o usuario', _id,
                hint: 'correo@ejemplo.com o usuario',
                tipo: TextInputType.emailAddress,
                error: _eId),
            Campo('Contraseña', _pass, obscure: true, error: _ePass),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                  onPressed: _recuperar, child: const Text('Recuperar acceso')),
            ),
            Boton('Entrar al taller', _entrar),
            Boton(
              'Crear cuenta de cliente',
              () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const RegistroScreen())),
              secundario: true,
            ),
            const SizedBox(height: 4),
            const Center(
                child: Text('¿Solo quieres consultar?', style: TextStyle(color: C.tenue))),
            const SizedBox(height: 10),
            Boton(
              'Consultar mi reparación con folio',
              () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ConsultaFolioScreen())),
              secundario: true,
            ),
          ],
        ),
      ),
    );
  }
}