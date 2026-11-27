import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/cliente.dart';
import '../models/rol.dart';
import 'clientes_screen.dart';
import 'equipos_screen.dart';
import 'login_screen.dart';
import 'notificaciones_screen.dart';
import 'reportes_screen.dart';
import 'repuestos_screen.dart';
import 'tareas_screen.dart';
import 'usuarios_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});
  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late final Cliente? _c = app.usuario?.cliente;
  late final _nombre = TextEditingController(text: _c?.nombre ?? '');
  late final _tel = TextEditingController(text: _c?.telefono ?? '');
  late final _correo = TextEditingController(text: _c?.correo ?? '');
  late final _user = TextEditingController(text: _c?.usuario ?? '');
  String? _eN, _eT, _eC, _eU;
  static final _rxMail = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _rxUser = RegExp(r'^[A-Za-z0-9_.]{4,20}$');

  void _ir(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  void _guardar() {
    setState(() {
      _eN = _nombre.text.trim().length < 3 ? 'Escribe tu nombre (mín. 3 letras)' : null;
      _eT = !RegExp(r'^\d{10}$').hasMatch(_tel.text.replaceAll(' ', ''))
          ? 'El teléfono debe tener 10 dígitos'
          : null;
      _eC = !_rxMail.hasMatch(_correo.text.trim()) ? 'Correo no válido' : null;
      _eU = !_rxUser.hasMatch(_user.text.trim())
          ? 'De 4 a 20 caracteres: letras, números, punto o guion bajo'
          : null;
    });
    if ([_eN, _eT, _eC, _eU].any((e) => e != null)) return;
    final err = app.actualizarPerfil(
      nombre: _nombre.text,
      telefono: _tel.text.replaceAll(' ', ''),
      correo: _correo.text,
      usuarioNombre: _user.text,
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
    aviso(context, 'Perfil actualizado');
  }

  Future<void> _cambiarPass() async {
    final v = await dialogoCampos(
        context, 'Cambiar contraseña', ['Contraseña actual', 'Nueva contraseña', 'Confirmar nueva'],
        obscure: true);
    if (!mounted || v == null) return;
    if (v[1] != v[2]) {
      aviso(context, 'La confirmación no coincide');
      return;
    }
    final err = app.cambiarContrasena(v[0], v[1]);
    aviso(context, err ?? 'Contraseña actualizada');
  }

  Future<void> _eliminarCuenta() async {
    final ok = await confirmar(
        context,
        'Eliminar mi cuenta',
        'Tu cuenta se desactivará y ya no podrás iniciar sesión. Tus reparaciones se conservan en el taller. ¿Continuar?',
        boton: 'Eliminar cuenta');
    if (!ok || !mounted) return;
    app.desactivarMiCuenta();
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  void _cerrarSesion() {
    app.cerrarSesion();
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  Widget _item(String t, VoidCallback onTap) => Tarjeta(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      );

  List<Widget> _formCliente() => [
        Campo('Nombre', _nombre, error: _eN),
        Campo('Teléfono', _tel, tipo: TextInputType.phone, error: _eT),
        Campo('Correo', _correo, tipo: TextInputType.emailAddress, error: _eC),
        Campo('Nombre de usuario', _user, error: _eU),
        Boton('Guardar cambios', _guardar),
        Tarjeta(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Row(children: [
            const Expanded(child: Text('Avisos por cambio de etapa')),
            Switch(
              value: _c!.notificar,
              onChanged: (v) {
                app.alternarNotificaciones(v);
                setState(() {});
              },
            ),
          ]),
        ),
        Boton('Cambiar contraseña', _cambiarPass, secundario: true),
        Boton('Eliminar mi cuenta', _eliminarCuenta, peligro: true),
      ];

  List<Widget> _menuStaff() {
    final rol = app.rol;
    void pronto() => aviso(context, 'Próximamente');
    return [
      Tarjeta(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Correo', style: TextStyle(color: C.tenue, fontSize: 12)),
          Text(app.usuario?.correo ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Usuario', style: TextStyle(color: C.tenue, fontSize: 12)),
          Text(app.usuario?.nombreUsuario ?? '',
              style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      ),
      if (rol.esAdmin) _item('Datos del taller', pronto),
      if (rol.gestionarUsuarios) _item('Técnicos y usuarios', () => _ir(const UsuariosScreen())),
      if (rol.verClientes) _item('Clientes', () => _ir(const ClientesScreen())),
      if (rol.esAdmin) _item('Equipos', () => _ir(const EquiposScreen())),
      if (rol.esAdmin) _item('Plantilla de remisión', pronto),
      _item('Notificaciones', () => _ir(const NotificacionesScreen())),
      if (rol.verRepuestos) _item('Repuestos', () => _ir(const RepuestosScreen())),
      if (rol.verReportes) _item('Reportes', () => _ir(const ReportesScreen())),
      if (rol.verTareas) _item('Mis tareas de hoy', () => _ir(const TareasScreen())),
      if (rol.esAdmin) _item('Respaldo de datos', pronto),
      Boton('Cambiar contraseña', _cambiarPass, secundario: true),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final u = app.usuario;
    return Pantalla(
      cabecera: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(children: [
          const Logo(tam: 64),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(u?.nombre ?? 'Tecnoline 3G',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              Text('${app.rol.nombre} · Tecnoline 3G',
                  style: const TextStyle(color: C.tenue)),
            ]),
          ),
        ]),
      ),
      hijos: app.rol == Rol.cliente && _c != null ? _formCliente() : _menuStaff(),
      abajo: Boton('Cerrar sesión', _cerrarSesion, peligro: true),
    );
  }
}