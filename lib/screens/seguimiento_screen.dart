import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../models/reparacion.dart';
import '../data/app_state.dart';
import '../models/rol.dart';
import 'cotizacion_screen.dart';

class SeguimientoScreen extends StatelessWidget {
  final Reparacion r;
  const SeguimientoScreen(this.r, {super.key});

  Widget _paso(int i, String t, String s) {
    final hecho = i < r.paso, activo = i == r.paso;
    final color = hecho
        ? const Color(0xFF16A34A)
        : activo
            ? const Color(0xFFF59E0B)
            : const Color(0xFF5B5380);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: color,
          child: hecho
              ? const Icon(Icons.check, size: 18, color: Colors.white)
              : Text('${i + 1}', style: const TextStyle(fontSize: 13, color: Colors.white)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            Text(s, style: const TextStyle(color: C.tenue, fontSize: 13)),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            Text('Entrega estimada: ${fecha(r.fechaEstimadaEntrega)}',
                style: const TextStyle(color: Colors.white)),
          ]),
        ),
        Tarjeta(
          child: Column(children: [
            _paso(0, 'Equipo recibido', '${fecha(r.fechaIngreso)} · Sucursal'),
            _paso(1, 'Diagnóstico', r.equipo.descripcionFalla),
            _paso(2, 'Cotización aprobada',
                r.cotizacionPendiente ? 'Esperando aprobación del cliente' : 'Aprobada por el cliente'),
            _paso(3, 'En reparación', 'Técnico trabajando en el equipo'),
            _paso(4, 'Listo para entrega', 'Te avisaremos al terminar'),
          ]),
        ),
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
                if (r.cotizacionPendiente && app.usuario?.rol == Rol.cliente)
          Boton('Revisar cotización', () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => CotizacionScreen(r)))),
        Boton('Descargar comprobante (PDF)', () => aviso(context, 'Comprobante descargado')),
        Boton('Contactar al taller', () => aviso(context, 'Abriendo contacto del taller…'),
            secundario: true),
      ]),
    );
  }
}