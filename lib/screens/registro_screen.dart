import 'package:flutter/material.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import 'home_shell.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});
  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _nombre = TextEditingController();
  final _tel = TextEditingController();
  final _correo = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  String? _eN, _eT, _eC, _eU, _eP, _eP2;
  static final _rxMail = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _rxUser = RegExp(r'^[A-Za-z0-9_.]{4,20}$');

  void _crear() {
    setState(() {
      _eN = _nombre.text.trim().length < 3 ? 'Escribe tu nombre (mín. 3 letras)' : null;
      _eT = !RegExp(r'^\d{10}$').hasMatch(_tel.text.replaceAll(' ', ''))
          ? 'El teléfono debe tener 10 dígitos'
          : null;
      _eC = !_rxMail.hasMatch(_correo.text.trim()) ? 'Correo no válido' : null;
      _eU = !_rxUser.hasMatch(_user.text.trim())
          ? 'De 4 a 20 caracteres: letras, números, punto o guion bajo'
          : null;
      _eP = AppState.validarContrasena(_pass.text);
      _eP2 = _pass.text != _pass2.text ? 'Las contraseñas no coinciden' : null;
    });
    if ([_eN, _eT, _eC, _eU, _eP, _eP2].any((e) => e != null)) return;

    final err = app.registrarCliente(
      nombre: _nombre.text,
      telefono: _tel.text.replaceAll(' ', ''),
      correo: _correo.text,
      usuarioNombre: _user.text,
      contrasena: _pass.text,
    );
    if (err != null) {
      setState(() {
        if (err.contains('correo')) {
          _eC = err;
        } else {
          _eU = err;
        }
      });
      return;
    }
    app.login(_correo.text.trim(), _pass.text);
    aviso(context, 'Cuenta creada. ¡Bienvenido!');
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => const HomeShell()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Pantalla(
      sup: 'Nuevo cliente',
      titulo: 'Crear cuenta',
      hijos: [
        Campo('Nombre completo', _nombre, hint: 'Ana Pérez', error: _eN),
        Campo('Teléfono', _tel,
            hint: '10 dígitos', tipo: TextInputType.phone, error: _eT),
        Campo('Correo', _correo,
            hint: 'correo@ejemplo.com', tipo: TextInputType.emailAddress, error: _eC),
        Campo('Nombre de usuario', _user, hint: 'ana_perez', error: _eU),
        Campo('Contraseña', _pass, obscure: true, hint: 'Mín. 8, con letras y números', error: _eP),
        Campo('Confirmar contraseña', _pass2, obscure: true, error: _eP2),
      ],
      abajo: Boton('Crear cuenta', _crear),
    );
  }
}