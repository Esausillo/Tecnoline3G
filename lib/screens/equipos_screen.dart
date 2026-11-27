import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/rol.dart';
import 'equipo_detalle_screen.dart';
import 'equipo_form_screen.dart';

class EquiposScreen extends StatefulWidget {
  const EquiposScreen({super.key});
  @override
  State<EquiposScreen> createState() => _EquiposScreenState();
}

class _EquiposScreenState extends State<EquiposScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final lista = app.equiposVisibles
            .where((e) =>
                '${e.marca} ${e.modelo} ${e.tipo} ${e.imei} ${e.cliente.nombre}'
                    .toLowerCase()
                    .contains(_q.toLowerCase()))
            .toList();
        return Pantalla(
          titulo: app.rol == Rol.cliente ? 'Mis equipos' : 'Equipos',
          hijos: [
            Buscador('Buscar por marca, modelo o IMEI', (v) => setState(() => _q = v)),
            if (lista.isEmpty)
              const Vacio('No hay equipos registrados', icono: Icons.devices_other),
            for (final e in lista)
              Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => EquipoDetalleScreen(e))),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${e.marca} ${e.modelo}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(
                          app.rol == Rol.cliente
                              ? '${e.tipo} · ${e.descripcionFalla}'
                              : '${e.cliente.nombre} · ${e.tipo} · ${e.descripcionFalla}',
                          style: const TextStyle(color: C.tenue),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                  const Icon(Icons.chevron_right, color: C.tenue),
                ]),
              ),
          ],
          abajo: Boton('+ Registrar equipo', () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const EquipoFormScreen()))),
        );
      },
    );
  }
}