import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/rol.dart';
import '../models/usuario.dart';

class UsuariosScreen extends StatelessWidget {
  const UsuariosScreen({super.key});

  Future<void> _restablecer(BuildContext context, Usuario u) async {
    final ok = await confirmar(context, 'Restablecer contraseña',
        'Se generará una contraseña temporal para ${u.nombre}. La anterior dejará de funcionar.',
        boton: 'Restablecer');
    if (!ok || !context.mounted) return;
    final t = app.restablecerContrasena(u);
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: C.tarjeta,
        title: const Text('Contraseña temporal'),
        content: Text(
            'Entrégasela a ${u.nombre}:\n\n$t\n\nDebe cambiarla desde su perfil al entrar.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Listo'))
        ],
      ),
    );
  }

  Widget _titulo(String t) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 12),
        child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      );

  Widget _fila(BuildContext context, Usuario u, String detalle) => Tarjeta(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        onTap: () => _restablecer(context, u),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(u.nombre,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Text(detalle, style: const TextStyle(color: C.tenue, fontSize: 13)),
            ]),
          ),
          ChipEstado(u.rol.nombre),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final admins = app.usuarios.where((u) => u.rol == Rol.admin).toList();
    final tecnicos = app.usuarios.where((u) => u.rol == Rol.tecnico).toList();
    final clientes = app.clientes.where((c) => c.tieneCuenta).toList();
    return Pantalla(
      sup: 'Administración',
      titulo: 'Técnicos y usuarios',
      sub: 'Toca una cuenta para restablecer su contraseña.',
      hijos: [
        _titulo('Administradores'),
        for (final u in admins) _fila(context, u, u.correo),
        _titulo('Técnicos'),
        if (tecnicos.isEmpty)
          const Tarjeta(child: Text('Aún no hay técnicos', style: TextStyle(color: C.tenue))),
        for (final u in tecnicos)
          _fila(context, u, '${u.correo} · ${u.tecnico?.especialidad ?? ''}'),
        _titulo('Clientes con cuenta'),
        if (clientes.isEmpty)
          const Tarjeta(child: Text('Aún no hay clientes con cuenta', style: TextStyle(color: C.tenue))),
        for (final c in clientes) _fila(context, Usuario.deCliente(c), c.correo),
      ],
    );
  }
}