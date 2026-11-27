import 'package:flutter/material.dart';
import '../core/navegacion.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/etapa.dart';
import '../models/rol.dart';
import 'alta_reparacion_screen.dart';

class ReparacionesScreen extends StatefulWidget {
  const ReparacionesScreen({super.key});
  @override
  State<ReparacionesScreen> createState() => _ReparacionesScreenState();
}

class _ReparacionesScreenState extends State<ReparacionesScreen> {
  String _q = '';
  Etapa? _etapa;
  DateTime? _dia;

  Future<void> _elegirDia() async {
    final h = soloDia(ahoraMx());
    final d = await showDatePicker(
      context: context,
      initialDate: _dia ?? h,
      firstDate: h.subtract(const Duration(days: 730)),
      lastDate: h.add(const Duration(days: 365)),
    );
    if (d != null && mounted) setState(() => _dia = d);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final q = _q.toLowerCase();
        final lista = app.visibles
            .where((r) =>
                (_etapa == null || r.estatusActual == _etapa) &&
                (_dia == null || mismoDia(r.fechaIngreso, _dia!)) &&
                (q.isEmpty ||
                    '${r.folio} ${r.cliente.nombre} ${r.titulo} ${r.equipo.imei}'
                        .toLowerCase()
                        .contains(q)))
            .toList()
          ..sort((a, b) => b.folio.compareTo(a.folio));
        final titulo = switch (app.rol) {
          Rol.cliente => 'Mis reparaciones',
          Rol.tecnico => 'Reparaciones asignadas',
          Rol.admin => 'Reparaciones',
        };
        return Pantalla(
          titulo: titulo,
          hijos: [
            Buscador('Buscar por folio, cliente o equipo', (v) => setState(() => _q = v)),
            Wrap(spacing: 8, runSpacing: 8, children: [
              Pildora('Todas', _etapa == null, () => setState(() => _etapa = null)),
              for (final e in Etapa.values)
                Pildora(e.nombre, _etapa == e, () => setState(() => _etapa = e)),
            ]),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              Pildora(_dia == null ? 'Filtrar por fecha de ingreso' : 'Ingreso: ${fecha(_dia!)}',
                  _dia != null, _elegirDia),
              if (_dia != null)
                Pildora('Quitar fecha', false, () => setState(() => _dia = null)),
            ]),
            const SizedBox(height: 16),
            if (lista.isEmpty)
              const Vacio('No hay reparaciones con esos filtros',
                  icono: Icons.build_circle_outlined),
            for (final r in lista)
              FilaReparacion(
                r,
                largo: true,
                mostrarCliente: app.rol != Rol.cliente,
                onTap: () => abrirOrden(context, r),
                onQuitar: app.rol.esAdmin ? () => borrarOrden(context, r) : null,
              ),
          ],
          abajo: app.rol.altaReparacion
              ? Boton('+ Alta de reparación', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AltaReparacionScreen())))
              : null,
        );
      },
    );
  }
}