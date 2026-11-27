import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import 'home_shell.dart';

class ConfiguracionInicialScreen extends StatefulWidget {
  const ConfiguracionInicialScreen({super.key});
  @override
  State<ConfiguracionInicialScreen> createState() => _ConfiguracionInicialScreenState();
}

class _ConfiguracionInicialScreenState extends State<ConfiguracionInicialScreen> {
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  String? _eN, _eC, _eU, _eP, _eP2;
  static final _rxMail = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _rxUser = RegExp(r'^[A-Za-z0-9_.]{4,20}$');

  void _crear() {
    setState(() {
      _eN = _nombre.text.trim().length < 3 ? 'Escribe tu nombre (mín. 3 letras)' : null;
      _eC = !_rxMail.hasMatch(_correo.text.trim()) ? 'Correo no válido' : null;
      _eU = !_rxUser.hasMatch(_user.text.trim())
          ? 'De 4 a 20 caracteres: letras, números, punto o guion bajo'
          : null;
      _eP = AppState.validarContrasena(_pass.text);
      _eP2 = _pass.text != _pass2.text ? 'Las contraseñas no coinciden' : null;
    });
    if ([_eN, _eC, _eU, _eP, _eP2].any((e) => e != null)) return;

    final err = app.crearAdminInicial(
      nombre: _nombre.text,
      correo: _correo.text,
      usuarioNombre: _user.text,
      contrasena: _pass.text,
    );
    if (err != null) {
      aviso(context, err);
      return;
    }
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => const HomeShell()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Pantalla(
      cabecera: const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Align(alignment: Alignment.centerLeft, child: Logo(tam: 80)),
      ),
      sup: 'Bienvenido a Tecnoline 3G',
      titulo: 'Configura tu taller',
      sub: 'Crea la cuenta del administrador. Desde ahí darás de alta servicios, técnicos y clientes.',
      hijos: [
        Campo('Nombre del administrador', _nombre, hint: 'Tu nombre', error: _eN),
        Campo('Correo', _correo,
            hint: 'correo@ejemplo.com', tipo: TextInputType.emailAddress, error: _eC),
        Campo('Nombre de usuario', _user, hint: 'admin', error: _eU),
        Campo('Contraseña', _pass,
            obscure: true, hint: 'Mín. 8, con letras y números', error: _eP),
        Campo('Confirmar contraseña', _pass2, obscure: true, error: _eP2),
        const Text('Guarda bien estos datos: son la llave de todo el taller.',
            style: TextStyle(color: C.tenue, fontSize: 12)),
      ],
      abajo: Boton('Crear taller y entrar', _crear),
    );
  }
}