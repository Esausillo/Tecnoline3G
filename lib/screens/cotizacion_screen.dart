import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/reparacion.dart';

class CotizacionScreen extends StatelessWidget {
  final Reparacion r;
  const CotizacionScreen(this.r, {super.key});

  Widget _fila(String a, String v, {bool fuerte = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
            child: Text(a,
                style: TextStyle(
                    fontSize: fuerte ? 20 : 16,
                    fontWeight: fuerte ? FontWeight.w800 : FontWeight.w500)),
          ),
          Text(v,
              style: TextStyle(
                  fontSize: fuerte ? 20 : 16,
                  fontWeight: fuerte ? FontWeight.w800 : FontWeight.w700)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final dif = r.costoTotal - r.totalServicios;
    return Pantalla(
      sup: 'Orden ${r.folio}',
      titulo: 'Cotización',
      sub: r.titulo,
      hijos: [
        Tarjeta(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Detalle del servicio',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final s in r.serviciosAplicados)
              _fila(s.recomendado ? '${s.servicio.nombre} (recomendado)' : s.servicio.nombre,
                  money(s.precioAplicado)),
            if (dif > 0.5) _fila('Mano de obra / otros', money(dif)),
            if (dif < -0.5) _fila('Descuento', money(dif)),
            const Divider(color: C.borde),
            _fila('Total', money(r.costoTotal), fuerte: true),
          ]),
        ),
        Tarjeta(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Text('Entrega estimada: ${fecha(r.fechaEstimadaEntrega)} · Garantía: 30 días',
              style: const TextStyle(color: C.tenue)),
        ),
        const Tarjeta(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Text(
              'Al aprobar, el taller inicia la reparación y recibirás avisos de cada etapa.',
              style: TextStyle(color: C.tenue)),
        ),
      ],
      abajo: Column(mainAxisSize: MainAxisSize.min, children: [
        Boton('Aprobar cotización', () {
          app.aprobarCotizacion(r);
          aviso(context, 'Cotización aprobada');
          Navigator.pop(context);
        }),
        Boton('Rechazar', () {
          app.rechazarCotizacion(r);
          aviso(context, 'Cotización rechazada');
          Navigator.pop(context);
        }, secundario: true),
      ]),
    );
  }
}