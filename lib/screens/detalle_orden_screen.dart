import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/etapa.dart';
import '../models/reparacion.dart';
import 'hoja_remision_screen.dart';
import '../models/rol.dart';

const _op = [
  ('Recibido', Etapa.recibido, false),
  ('Diagnóstico', Etapa.enDiagnostico, false),
  ('Cotización', Etapa.enDiagnostico, true),
  ('Reparando', Etapa.enReparacion, false),
  ('Listo', Etapa.listoParaEntrega, false),
  ('Entregado', Etapa.entregado, false),
];

class DetalleOrdenScreen extends StatefulWidget {
  final Reparacion r;
  const DetalleOrdenScreen(this.r, {super.key});
  @override
  State<DetalleOrdenScreen> createState() => _DetalleOrdenScreenState();
}

class _DetalleOrdenScreenState extends State<DetalleOrdenScreen> {
  final _nota = TextEditingController();
  late int _sel = _inicial();

  int _inicial() {
    final i = _op.indexWhere((o) =>
        o.$2 == widget.r.estatusActual && o.$3 == widget.r.cotizacionPendiente);
    return i >= 0 ? i : 3;
  }

  void _guardar() {
    final o = _op[_sel];
    app.cambiarEstatus(widget.r, o.$2, comentario: _nota.text.trim(), cotizacion: o.$3);
    aviso(context, 'Estado guardado y cliente notificado');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    return Pantalla(
      sup: 'Orden ${r.folio}',
      titulo: r.equipo.modelo,
      hijos: [
        Tarjeta(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.cliente.nombre,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text('${r.equipo.descripcionFalla} · ${r.cliente.telefono}',
                style: const TextStyle(color: C.tenue)),
          ]),
        ),
        const Text('Cambiar estado',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
                              for (var i = 0; i < _op.length; i++)
            if (_op[i].$2 != Etapa.entregado || app.rol.cobrar)
              Pildora(_op[i].$1, _sel == i, () => setState(() => _sel = i)),
        ]),
        const SizedBox(height: 14),
        Tarjeta(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Repuesto: ${r.repuesto}', style: const TextStyle(color: C.tenue)),
            Text(money(r.costoTotal),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ]),
        ),
        Campo('Nota para el cliente', _nota, hint: 'Ej. Pantalla instalada, probando táctil'),
      ],
      abajo: Column(mainAxisSize: MainAxisSize.min, children: [
        Boton('Guardar y avisar al cliente', _guardar),
        Boton('Ver hoja de remisión', () {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => HojaRemisionScreen(r)));
        }, secundario: true),
      ]),
    );
  }
}