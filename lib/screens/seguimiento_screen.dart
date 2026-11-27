import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/reparacion.dart';
import '../models/rol.dart';
import 'cotizacion_screen.dart';

class SeguimientoScreen extends StatelessWidget {
  final Reparacion r;
  const SeguimientoScreen(this.r, {super.key});

  Widget _fila(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a, style: const TextStyle(color: C.tenue)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(b,
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final conSesion = app.usuario != null; // sin sesión no se muestran costos
        final esCliente = app.usuario?.rol == Rol.cliente;
        return Pantalla(
          sup: 'Orden ${r.folio}',
          titulo: r.equipo.modelo,
          sub: r.detalles,
          hijos: [
            Tarjeta(
              padding: const EdgeInsets.all(22),
              gradiente: const LinearGradient(colors: [C.primario, C.primario]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Estado actual', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 4),
                Text(r.etiqueta(largo: true),
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Entrega estimada: ${fecha(r.fechaEstimadaEntrega)}'),
              ]),
            ),
            Tarjeta(
              child: Column(children: [
                _fila('Técnico', r.tecnico.nombre),
                _fila('Servicios',
                    r.serviciosAplicados.isEmpty
                        ? '—'
                        : r.serviciosAplicados.map((s) => s.servicio.nombre).join(', ')),
                if (conSesion) ...[
                  _fila('Costo total', money(r.costoTotal)),
                  _fila('Anticipo', money(r.anticipo)),
                  _fila('Saldo', money(r.calcularSaldo())),
                ],
              ]),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 4, bottom: 12),
              child: Text('Historial',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            Tarjeta(child: LineaTiempo(r)),
            Tarjeta(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Nota del técnico', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(r.notaTecnico.isEmpty ? 'Sin comentarios por ahora' : r.notaTecnico,
                    style: const TextStyle(color: C.tenue)),
              ]),
            ),
          ],
          abajo: Column(mainAxisSize: MainAxisSize.min, children: [
            if (r.cotizacionPendiente && esCliente)
              Boton('Revisar cotización', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => CotizacionScreen(r)))),
            Boton('Descargar comprobante (PDF)', () => aviso(context, 'Comprobante descargado'),
                secundario: true),
            Boton('Contactar al taller', () => aviso(context, 'Abriendo contacto del taller…'),
                secundario: true),
          ]),
        );
      },
    );
  }
}