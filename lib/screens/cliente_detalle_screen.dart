import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/cliente.dart';
import '../models/etapa.dart';
import '../core/mensajes.dart';

class ClienteDetalleScreen extends StatelessWidget {
  final Cliente c;
  const ClienteDetalleScreen(this.c, {super.key});

  @override
  Widget build(BuildContext context) {
    final reps = app.reparacionesDe(c);
    final pagado = reps.fold<double>(
        0, (s, r) => s + (r.estatusActual == Etapa.entregado ? r.costoTotal : r.anticipo));

    Widget stat(String v, String t) => Expanded(
          child: Tarjeta(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              Text(t, style: const TextStyle(color: C.tenue)),
            ]),
          ),
        );

    return Pantalla(
      cabecera: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: C.primario,
            child: Text(c.iniciales,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          ),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.nombre, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            Text(c.telefono.isEmpty ? '—' : c.telefono,
                style: const TextStyle(color: C.tenue)),
          ]),
        ]),
      ),
      hijos: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          stat('${reps.length}', 'Reparaciones'),
          const SizedBox(width: 10),
          stat(money(pagado), 'Total pagado'),
        ]),
        const Text('Historial', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        for (final r in reps)
          Tarjeta(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.titulo,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text(
                      r.estatusActual == Etapa.entregado
                          ? '${r.folio} · ${fecha(r.fechaIngreso)}'
                          : r.folio,
                      style: const TextStyle(color: C.tenue)),
                ]),
              ),
              ChipEstado(r.etiqueta()),
            ]),
          ),
      ],
      abajo: Column(mainAxisSize: MainAxisSize.min, children: [
                Boton('Enviar mensaje por WhatsApp', () async {
          final ok = await abrirWhatsApp(c.telefono,
              'Hola ${c.nombre.split(' ').first}, te escribimos de Tecnoline 3G.');
          if (!ok && context.mounted) aviso(context, 'No se pudo abrir WhatsApp');
        }),
        Boton('Llamar', () async {
          final ok = await llamar(c.telefono);
          if (!ok && context.mounted) aviso(context, 'No se pudo abrir el teléfono');
        }, secundario: true),
                Boton('Eliminar cliente', () async {
          if (await borrarCliente(context, c) && context.mounted) {
            Navigator.pop(context);
          }
        }, peligro: true),
      ]),
    );
  }
}