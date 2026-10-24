import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/rol.dart';

class UsuariosScreen extends StatelessWidget {
  const UsuariosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admins = app.usuarios.where((u) => u.rol == Rol.admin).toList();
    final tecnicos = app.usuarios.where((u) => u.rol == Rol.tecnico).toList();
    final clientes = app.clientes.where((c) => c.correo.isNotEmpty).toList();

    Widget titulo(String t) => Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 12),
          child: Text(t,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        );

    Widget fila(String nombre, String detalle, String rol) => Tarjeta(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(nombre,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text(detalle, style: const TextStyle(color: C.tenue, fontSize: 13)),
              ]),
            ),
            ChipEstado(rol),
          ]),
        );

    return Pantalla(
      sup: 'Administración',
      titulo: 'Técnicos y usuarios',
      hijos: [
        titulo('Administradores'),
        for (final u in admins) fila(u.nombre, u.correo, u.rol.nombre),
        titulo('Técnicos'),
        for (final u in tecnicos)
          fila(u.nombre, '${u.correo} · ${u.tecnico?.especialidad ?? ''}', u.rol.nombre),
        titulo('Clientes con cuenta'),
        for (final c in clientes) fila(c.nombre, c.correo, Rol.cliente.nombre),
      ],
    );
  }
}