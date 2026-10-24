import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/rol.dart';
import 'login_screen.dart';
import 'notificaciones_screen.dart';
import 'reportes_screen.dart';
import 'repuestos_screen.dart';
import 'tareas_screen.dart';
import 'usuarios_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  Widget _item(String t, VoidCallback onTap, {Color? color}) => Tarjeta(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Text(t,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: color)),
      );

  void _ir(BuildContext c, Widget w) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final rol = app.rol;
    void pronto() => aviso(context, 'Próximamente');

    return Pantalla(
      cabecera: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(children: [
          const Logo(tam: 64),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(app.usuario?.nombre ?? 'Tecnoline 3G',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              Text('${rol.nombre} · Tecnoline 3G',
                  style: const TextStyle(color: C.tenue)),
            ]),
          ),
        ]),
      ),
      hijos: [
        if (rol.esAdmin) _item('Datos del taller', pronto),
        if (rol.gestionarUsuarios)
          _item('Técnicos y usuarios', () => _ir(context, const UsuariosScreen())),
        if (rol.esAdmin) _item('Plantilla de remisión', pronto),
        if (rol != Rol.cliente)
          _item('Notificaciones', () => _ir(context, const NotificacionesScreen())),
        if (rol.esAdmin) _item('Respaldo de datos', pronto),
        if (rol.verRepuestos)
          _item('Repuestos', () => _ir(context, const RepuestosScreen())),
        if (rol.verReportes)
          _item('Reportes', () => _ir(context, const ReportesScreen())),
        if (rol.verTareas)
          _item('Mis tareas de hoy', () => _ir(context, const TareasScreen())),
        if (rol == Rol.cliente)
          Tarjeta(
            child: Text(app.usuario?.correo ?? '',
                style: const TextStyle(color: C.tenue)),
          ),
      ],
      abajo: _item('Cerrar sesión', () {
        app.cerrarSesion();
        Navigator.pushAndRemoveUntil(
            context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
      }, color: C.rojo),
    );
  }
}