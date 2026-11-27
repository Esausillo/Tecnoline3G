import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/etapa.dart';
import '../models/reparacion.dart';
import '../models/servicio.dart';
import 'entrega_cobro_screen.dart';
import 'hoja_remision_screen.dart';
import '../models/rol.dart';
import '../core/mensajes.dart';

class DetalleOrdenScreen extends StatefulWidget {
  final Reparacion r;
  const DetalleOrdenScreen(this.r, {super.key});
  @override
  State<DetalleOrdenScreen> createState() => _DetalleOrdenScreenState();
}

class _DetalleOrdenScreenState extends State<DetalleOrdenScreen> {
  late final _dx = TextEditingController(text: widget.r.diagnostico);
  late final _det = TextEditingController(text: widget.r.detalles);
  final _nota = TextEditingController();
  Etapa? _sel;
  Servicio? _srv;

  Reparacion get r => widget.r;

  void _guardarDx() {
    if (_dx.text.trim().length < 5) {
      aviso(context, 'Escribe el diagnóstico (mín. 5 caracteres)');
      return;
    }
    app.guardarDiagnostico(r, _dx.text.trim(), detalles: _det.text.trim());
    aviso(context, 'Diagnóstico guardado');
  }

  void _addServicio() {
    if (_srv == null) {
      aviso(context, 'Elige un servicio');
      return;
    }
    final err = app.recomendarServicio(r, _srv!);
    if (err != null) {
      aviso(context, err);
      return;
    }
    setState(() => _srv = null);
    aviso(context, 'Servicio recomendado agregado');
  }

  void _cambiarEtapa() {
    if (_sel == null) {
      aviso(context, 'Elige la nueva etapa');
      return;
    }
    final err = app.cambiarEstatus(r, _sel!, comentario: _nota.text.trim());
    if (err != null) {
      aviso(context, err);
      return;
    }
    _nota.clear();
    setState(() => _sel = null);
        aviso(context, 'Etapa actualizada');
    avisarCliente(context, r);
  }

  void _enviarCotizacion() {
    final err = app.solicitarAprobacion(r);
    aviso(context, err ?? 'Cotización enviada al cliente');
  }

  Widget _fila(String a, String b, {bool fuerte = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(a,
                style: TextStyle(
                    color: fuerte ? Colors.white : C.tenue,
                    fontWeight: fuerte ? FontWeight.w800 : FontWeight.w500,
                    fontSize: fuerte ? 17 : 14)),
          ),
          Text(b,
              style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: fuerte ? 17 : 14)),
        ]),
      );

  Widget _titulo(String t) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final puede = app.rol.cambiarEstados;
        final opciones =
            r.estatusActual.siguientes.where((e) => e != Etapa.entregado).toList();
        final disponibles = app.servicios
            .where((s) => s.activo && !r.serviciosAplicados.any((x) => x.servicio == s))
            .toList();
        return Pantalla(
          sup: 'Orden ${r.folio}',
          titulo: r.equipo.modelo,
          sub: '${r.equipo.marca} · ${r.equipo.tipo}',
          hijos: [
            Tarjeta(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.cliente.nombre,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(
                    r.cliente.telefono.isEmpty
                        ? r.equipo.descripcionFalla
                        : '${r.equipo.descripcionFalla} · ${r.cliente.telefono}',
                    style: const TextStyle(color: C.tenue)),
                const SizedBox(height: 10),
                _fila('Técnico', r.tecnico.nombre),
                _fila('Ingreso', fecha(r.fechaIngreso)),
                _fila('Entrega estimada', fecha(r.fechaEstimadaEntrega)),
                _fila('Etapa actual', r.estatusActual.nombre),
                const Divider(color: C.borde),
                for (final s in r.serviciosAplicados)
                  _fila(s.recomendado ? '${s.servicio.nombre} (recomendado)' : s.servicio.nombre,
                      money(s.precioAplicado)),
                const Divider(color: C.borde),
                _fila('Costo total', money(r.costoTotal), fuerte: true),
                _fila('Anticipo', money(r.anticipo)),
                _fila('Saldo', money(r.calcularSaldo()), fuerte: true),
              ]),
            ),
            if (puede) ...[
              _titulo('Diagnóstico'),
              Campo('Diagnóstico', _dx, hint: 'Qué se encontró en el equipo', lineas: 3),
              Campo('Detalles', _det, lineas: 2),
              Boton('Guardar diagnóstico', _guardarDx, secundario: true),
              _titulo('Servicios recomendados'),
              Desplegable<Servicio>(
                'Agregar servicio',
                _srv,
                [
                  for (final s in disponibles)
                    DropdownMenuItem(
                        value: s, child: Text('${s.nombre} · ${money(s.precioBase)}')),
                ],
                (v) => setState(() => _srv = v),
                hint: 'Elegir servicio',
              ),
              Boton('Agregar servicio recomendado', _addServicio, secundario: true),
              _titulo('Actualizar etapa'),
              if (opciones.isEmpty)
                const Tarjeta(
                  child: Text('Esta reparación ya está en su etapa final.',
                      style: TextStyle(color: C.tenue)),
                )
              else ...[
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final e in opciones)
                    Pildora(e.nombre, _sel == e, () => setState(() => _sel = e)),
                ]),
                const SizedBox(height: 14),
                Campo('Comentario para el cliente', _nota,
                    hint: 'Ej. Pantalla instalada, probando táctil'),
                if (r.estatusActual == Etapa.enDiagnostico && !r.cotizacionPendiente)
                  Boton('Enviar cotización al cliente', _enviarCotizacion, secundario: true),
                if (r.cotizacionPendiente)
                  const Tarjeta(
                    child: Text('Esperando la aprobación de la cotización por el cliente.',
                        style: TextStyle(color: C.tenue)),
                  ),
                Boton('Guardar y avisar al cliente', _cambiarEtapa),
              ],
            ],
            _titulo('Historial de estados'),
            Tarjeta(child: LineaTiempo(r)),
                        Boton('Enviar WhatsApp al cliente', () => avisarCliente(context, r),
                secundario: true),
            Boton('Ver hoja de remisión', () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => HojaRemisionScreen(r))),
                secundario: true),
            if (app.rol.cobrar && r.estatusActual == Etapa.listoParaEntrega)
              Boton('Registrar entrega y cobro', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => EntregaCobroScreen(r)))),
            if (app.rol.esAdmin)
              Boton('Desactivar orden', () async {
                if (await borrarOrden(context, r) && context.mounted) {
                  Navigator.pop(context);
                }
              }, peligro: true),
          ],
        );
      },
    );
  }
}