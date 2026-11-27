import 'package:flutter/material.dart';
import '../core/widgets.dart';
import '../models/reparacion.dart';

class HojaRemisionScreen extends StatelessWidget {
  final Reparacion r;
  const HojaRemisionScreen(this.r, {super.key});

  Widget _fila(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(a, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 15)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(b,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    color: Colors.black, fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        ]),
      );

  Widget _firma(String t) => Expanded(
        child: Column(children: [
          Container(height: 1, color: Colors.black),
          const SizedBox(height: 6),
          Text(t, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final e = r.equipo;
    return Pantalla(
      sup: 'Orden ${r.folio}',
      titulo: 'Hoja de remisión',
      hijos: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            Row(children: [
              const Logo(tam: 46),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('TECNOLINE 3G',
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w800, fontSize: 17)),
                  Text('Soluciones tecnológicas',
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(r.folio,
                    style: const TextStyle(
                        color: Colors.black, fontWeight: FontWeight.w800)),
                Text(fecha(r.fechaIngreso),
                    style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
              ]),
            ]),
            const Divider(height: 24, color: Color(0xFFE5E7EB)),
            _fila('Cliente', r.cliente.nombre),
            _fila('Teléfono', r.cliente.telefono),
            _fila('Equipo', '${e.marca} ${e.modelo}'),
            _fila('IMEI / Serie', e.imei),
            _fila('Falla', e.descripcionFalla),
            _fila('Servicios', r.serviciosAplicados.isEmpty ? '—' : r.serviciosAplicados.map((s) => s.servicio.nombre).join(', ')),
            _fila('Accesorios', e.accesorios),
            _fila('Estado', r.etiqueta(largo: true)),
            _fila('Anticipo', money(r.anticipo)),
            _fila('Total estimado', money(r.costoTotal)),
            _fila('Saldo', money(r.calcularSaldo())),
            const SizedBox(height: 30),
            Row(children: [_firma('Firma del cliente'), const SizedBox(width: 20), _firma('Firma del taller')]),
          ]),
        ),
      ],
      abajo: Column(mainAxisSize: MainAxisSize.min, children: [
        Boton('Descargar PDF', () => aviso(context, 'PDF generado')),
        Boton('Compartir por WhatsApp', () => aviso(context, 'Compartiendo por WhatsApp…'),
            secundario: true),
      ]),
    );
  }
}