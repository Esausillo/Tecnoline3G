import 'package:flutter/material.dart';
import '../core/navegacion.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/etapa.dart';
import '../models/reparacion.dart';
import '../models/rol.dart';

class EquiposScreen extends StatefulWidget {
  const EquiposScreen({super.key});
  @override
  State<EquiposScreen> createState() => _EquiposScreenState();
}

class _EquiposScreenState extends State<EquiposScreen> {
  static const _filtros = ['Todos', 'Diagnóstico', 'Reparando', 'Listos'];
  int _f = 0;
  String _q = '';

  bool _pasa(Reparacion r) {
    final e = r.estatusActual;
    final ok = switch (_f) {
      0 => e != Etapa.entregado,
      1 => e == Etapa.enDiagnostico,
      2 => e == Etapa.enReparacion || e == Etapa.enControlCalidad,
      _ => e == Etapa.listoParaEntrega,
    };
    final q = _q.toLowerCase();
    return ok &&
        (q.isEmpty ||
            '${r.folio} ${r.cliente.nombre} ${r.equipo.imei} ${r.titulo}'
                .toLowerCase()
                .contains(q));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final lista = app.visibles.where(_pasa).toList()
          ..sort((a, b) => b.folio.compareTo(a.folio));
        return Pantalla(
        titulo: app.rol == Rol.cliente ? 'Mis equipos' : 'Equipos',
          hijos: [
            Buscador('Buscar por folio, cliente o IMEI', (v) => setState(() => _q = v)),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < _filtros.length; i++)
                Pildora(_filtros[i], _f == i, () => setState(() => _f = i)),
            ]),
            const SizedBox(height: 16),
            for (final r in lista) FilaReparacion(r, onTap: () => abrirOrden(context, r)),
          ],
        );
      },
    );
  }
}