import 'package:flutter/material.dart';
import '../core/navegacion.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/etapa.dart';

class DiagnosticosScreen extends StatelessWidget {
  const DiagnosticosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final lista = app.visibles
            .where((r) =>
                r.estatusActual == Etapa.recibido || r.estatusActual == Etapa.enDiagnostico)
            .toList()
          ..sort((a, b) {
            final pa = a.diagnostico.isEmpty ? 0 : 1, pb = b.diagnostico.isEmpty ? 0 : 1;
            return pa != pb ? pa.compareTo(pb) : b.folio.compareTo(a.folio);
          });
        return Pantalla(
          sup: 'Técnico',
          titulo: 'Diagnósticos',
          hijos: [
            if (lista.isEmpty)
              const Vacio('No hay diagnósticos pendientes', icono: Icons.fact_check_outlined),
            for (final r in lista)
              Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                onTap: () => abrirOrden(context, r),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.titulo,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('${r.folio} · ${r.cliente.nombre}',
                          style: const TextStyle(color: C.tenue)),
                    ]),
                  ),
                  ChipEstado(r.diagnostico.isEmpty ? 'Pendiente' : 'Registrado',
                      clave: r.diagnostico.isEmpty ? 'Media' : 'ok'),
                ]),
              ),
          ],
        );
      },
    );
  }
}