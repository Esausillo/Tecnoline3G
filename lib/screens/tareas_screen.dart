import 'package:flutter/material.dart';
import '../core/navegacion.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/etapa.dart';
import '../models/reparacion.dart';

class TareasScreen extends StatelessWidget {
  const TareasScreen({super.key});

  String _prioridad(Reparacion r) => switch (r.estatusActual) {
        Etapa.enReparacion => 'Alta',
        Etapa.enDiagnostico => 'Media',
        _ => 'Baja',
      };

  void _siguiente(BuildContext context, List<Reparacion> tareas) {
    final pend = tareas
        .where((r) => r.estatusActual == Etapa.enDiagnostico && !r.cotizacionPendiente)
        .toList();
    if (pend.isEmpty) return aviso(context, 'No hay más tareas pendientes');
    app.cambiarEstatus(pend.first, Etapa.enReparacion, comentario: 'Tarea iniciada');
    aviso(context, 'Tarea iniciada: ${pend.first.folio}');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final tareas = app.visibles
            .where((r) =>
                r.estatusActual == Etapa.enDiagnostico ||
                r.estatusActual == Etapa.enReparacion ||
                r.estatusActual == Etapa.enControlCalidad)
            .toList()
          ..sort((a, b) => b.estatusActual.index.compareTo(a.estatusActual.index));
        return Pantalla(
          sup: 'Técnico',
          titulo: 'Mis tareas de hoy',
          hijos: [
            if (tareas.isEmpty)
              const Tarjeta(
                  child: Text('Sin tareas pendientes 🎉',
                      style: TextStyle(color: C.tenue))),
            for (final r in tareas)
              Tarjeta(
                onTap: () => abrirOrden(context, r),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.titulo,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(
                          r.estatusActual == Etapa.enReparacion
                              ? '${r.folio} · En curso'
                              : r.folio,
                          style: const TextStyle(color: C.tenue)),
                    ]),
                  ),
                  ChipEstado(_prioridad(r)),
                ]),
              ),
          ],
          abajo: Boton('Iniciar siguiente tarea', () => _siguiente(context, tareas)),
        );
      },
    );
  }
}