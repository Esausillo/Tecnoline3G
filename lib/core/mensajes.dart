import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/etapa.dart';
import '../models/reparacion.dart';
import 'tema.dart';
import 'widgets.dart';

/// Deja solo dígitos. Si son 10, agrega la lada de México (52).
String telefonoWhatsApp(String tel) {
  final d = tel.replaceAll(RegExp(r'\D'), '');
  return d.length == 10 ? '52$d' : d;
}

bool telefonoValido(String tel) => tel.replaceAll(RegExp(r'\D'), '').length >= 10;

/// Mensaje sugerido según la etapa actual de la reparación.
String mensajeParaEtapa(Reparacion r) {
  final nombre = r.cliente.nombre.split(' ').first;
  final eq = '${r.equipo.marca} ${r.equipo.modelo}';
  final cuerpo = switch (r.estatusActual) {
    Etapa.recibido =>
      'recibimos tu $eq con el folio ${r.folio}. Costo: ${money(r.costoTotal)}, anticipo: ${money(r.anticipo)}. Entrega estimada: ${fecha(r.fechaEstimadaEntrega)}.',
    Etapa.enDiagnostico =>
      r.cotizacionPendiente
          ? 'tu $eq (folio ${r.folio}) ya tiene cotización: ${money(r.costoTotal)}. ¿Nos confirmas si la aprobamos?'
          : 'estamos revisando tu $eq (folio ${r.folio}). Te avisamos en cuanto tengamos el diagnóstico.',
    Etapa.enReparacion => 'ya estamos reparando tu $eq (folio ${r.folio}).',
    Etapa.enControlCalidad =>
      'tu $eq (folio ${r.folio}) está en control de calidad, casi listo.',
    Etapa.listoParaEntrega =>
      'tu $eq (folio ${r.folio}) ya está listo para entrega. Saldo por pagar: ${money(r.calcularSaldo())}.',
    Etapa.entregado =>
      'gracias por confiar en nosotros. Tu $eq (folio ${r.folio}) fue entregado.',
  };
  return 'Hola $nombre, te escribimos de Tecnoline 3G: $cuerpo';
}

/// Abre WhatsApp con el chat del cliente y el texto ya escrito.
Future<bool> abrirWhatsApp(String telefono, String mensaje) async {
  final tel = telefonoWhatsApp(telefono);
  if (tel.length < 10) return false;
  final uri = Uri.https('wa.me', '/$tel', {'text': mensaje});
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

Future<bool> llamar(String telefono) async {
  try {
    return await launchUrl(Uri(scheme: 'tel', path: telefono.replaceAll(RegExp(r'\D'), '')));
  } catch (_) {
    return false;
  }
}

/// Muestra el mensaje para revisarlo/editarlo y lo manda por WhatsApp.
Future<void> avisarCliente(BuildContext context, Reparacion r, {String? mensaje}) async {
  if (!telefonoValido(r.cliente.telefono)) {
    aviso(context, 'Este cliente no tiene un celular válido');
    return;
  }
  final ctrl = TextEditingController(text: mensaje ?? mensajeParaEtapa(r));
  final enviar = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      backgroundColor: C.tarjeta,
      title: Text('Avisar a ${r.cliente.nombre}'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('WhatsApp: ${r.cliente.telefono}',
              style: const TextStyle(color: C.tenue, fontSize: 12)),
          const SizedBox(height: 10),
          TextField(controller: ctrl, maxLines: 7, minLines: 4),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Ahora no')),
        FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Enviar por WhatsApp')),
      ],
    ),
  );
  if (enviar != true) return;
  final ok = await abrirWhatsApp(r.cliente.telefono, ctrl.text.trim());
  if (!context.mounted) return;
  if (!ok) aviso(context, 'No se pudo abrir WhatsApp');
}