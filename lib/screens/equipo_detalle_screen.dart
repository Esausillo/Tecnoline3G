import 'package:flutter/material.dart';
import '../core/navegacion.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/equipo.dart';
import '../models/rol.dart';
import 'alta_reparacion_screen.dart';
import 'citas_screen.dart';
import 'equipo_form_screen.dart';
import '../models/cita.dart';

class EquipoDetalleScreen extends StatelessWidget {
  final Equipo e;
  const EquipoDetalleScreen(this.e, {super.key});

  Widget _fila(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a, style: const TextStyle(color: C.tenue)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(b.isEmpty ? '—' : b,
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ]),
      );

  Widget _titulo(String t) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 12),
        child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final citas = [...e.citas]..sort((a, b) => b.fechaHora.compareTo(a.fechaHora));
        final reps = app.reparaciones.where((r) => r.equipo == e && r.activa).toList()
          ..sort((a, b) => b.folio.compareTo(a.folio));
        return Pantalla(
          sup: e.tipo,
          titulo: '${e.marca} ${e.modelo}',
          sub: e.cliente.nombre,
          hijos: [
            Tarjeta(
              child: Column(children: [
                _fila('Falla', e.descripcionFalla),
                _fila('IMEI / Serie', e.imei),
                _fila('Accesorios', e.accesorios),
              ]),
            ),
            _titulo('Citas'),
            if (citas.isEmpty)
              const Tarjeta(child: Text('Sin citas', style: TextStyle(color: C.tenue))),
            for (final c in citas)
              Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(children: [
                  Expanded(
                    child: Text('${fecha(c.fechaHora)} · ${horaTxt(c.fechaHora)}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  ChipEstado(c.estado.nombre),
                ]),
              ),
            _titulo('Reparaciones'),
            if (reps.isEmpty)
              const Tarjeta(
                  child: Text('Sin reparaciones', style: TextStyle(color: C.tenue))),
            for (final r in reps)
              FilaReparacion(r,
                  largo: true,
                  mostrarCliente: false,
                  onTap: () => abrirOrden(context, r)),
          ],
          abajo: Column(mainAxisSize: MainAxisSize.min, children: [
            if (app.rol.agendarCitas)
              Boton('Agendar cita', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => CitaFormScreen(equipo: e)))),
            if (app.rol.altaReparacion)
              Boton('Nueva reparación', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => AltaReparacionScreen(equipo: e))),
                  secundario: true),
            if (app.rol != Rol.tecnico)
              Boton('Editar equipo', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => EquipoFormScreen(equipo: e))),
                  secundario: true),
          ]),
        );
      },
    );
  }
}