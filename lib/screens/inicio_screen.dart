import 'package:flutter/material.dart';
import '../core/navegacion.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/cita.dart';
import '../models/cotizacion.dart';
import '../models/etapa.dart';
import '../models/notificacion.dart';
import '../models/rol.dart';
import 'alta_reparacion_screen.dart';
import 'citas_screen.dart';
import 'cotizador_screen.dart';
import 'diagnosticos_screen.dart';
import 'reparaciones_screen.dart';
import 'servicios_screen.dart';
import 'tecnicos_screen.dart';

class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  void _ir(BuildContext c, Widget w) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  Widget _titulo(String t) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      );

  Widget _stat(int n, String t) => Expanded(
        child: Tarjeta(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$n', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            Text(t, style: const TextStyle(color: C.tenue)),
          ]),
        ),
      );

  Widget _stats(List<(int, String)> l) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < l.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            _stat(l[i].$1, l[i].$2),
          ],
        ],
      );

  Widget _grande(String t, int n) => Tarjeta(
        padding: const EdgeInsets.all(22),
        gradiente: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [C.primario, Color(0xFF4A22B8)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text('$n', style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w800)),
        ]),
      );

  Widget _info(String a, String b, {VoidCallback? onTap}) => Tarjeta(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          Text(b, style: const TextStyle(color: C.tenue)),
        ]),
      );

  Widget _vacia(String t) =>
      Tarjeta(child: Text(t, style: const TextStyle(color: C.tenue)));

  Widget _cita(Cita c) => _info('${c.equipo.marca} ${c.equipo.modelo}',
      '${fecha(c.fechaHora)} · ${horaTxt(c.fechaHora)}');

  Widget _noti(BuildContext context, Notificacion n) => Tarjeta(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        onTap: n.reparacion == null ? null : () => abrirOrden(context, n.reparacion!),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(n.mensaje,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Text(n.detalle, style: const TextStyle(color: C.tenue)),
            ]),
          ),
          ChipEstado(n.hace, clave: n.tipo),
        ]),
      );

  // ---------------- CLIENTE ----------------
  List<Widget> _cliente(BuildContext context) {
    final activas = app.visibles
        .where((r) => r.estatusActual != Etapa.entregado)
        .toList()
      ..sort((a, b) => b.fechaIngreso.compareTo(a.fechaIngreso));
    final r = activas.isEmpty ? null : activas.first;
    final ahora = ahoraMx();
    final proximas = app.citasVisibles
        .where((c) => c.estado == EstadoCita.agendada && c.fechaHora.isAfter(ahora))
        .toList();
    final notis = app.notificacionesVisibles.take(3).toList();
    return [
      _titulo('Reparación activa'),
      if (r == null)
        _vacia('No tienes reparaciones activas')
      else
        Tarjeta(
          onTap: () => abrirOrden(context, r),
          padding: const EdgeInsets.all(22),
          gradiente: const LinearGradient(colors: [C.primario, Color(0xFF4A22B8)]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${r.titulo} · ${r.folio}', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            Text(r.etiqueta(largo: true),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('Entrega estimada: ${fecha(r.fechaEstimadaEntrega)}'),
          ]),
        ),
      _titulo('Próxima cita'),
      if (proximas.isEmpty) _vacia('No tienes citas próximas') else _cita(proximas.first),
      _titulo('Accesos rápidos'),
      Boton('Solicitar cotización', () => _ir(context, const CotizadorScreen())),
      Boton('Agendar cita', () => _ir(context, const CitaFormScreen()), secundario: true),
      _titulo('Notificaciones recientes'),
      if (notis.isEmpty) _vacia('Sin notificaciones') else ...notis.map((n) => _noti(context, n)),
    ];
  }

  // ---------------- TÉCNICO ----------------
  List<Widget> _tecnico(BuildContext context) {
    final vis = app.visibles;
    final hoy = ahoraMx();
    final citasHoy = app.citasVisibles
        .where((c) => c.estado == EstadoCita.agendada && mismoDia(c.fechaHora, hoy))
        .toList();
    final pendientes = vis
        .where((r) => r.estatusActual == Etapa.enDiagnostico && r.diagnostico.isEmpty)
        .length;
    final grupos = <Widget>[];
    for (final e in Etapa.values.where((e) => e != Etapa.entregado)) {
      final items = vis.where((r) => r.estatusActual == e).toList();
      if (items.isEmpty) continue;
      grupos.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text('${e.nombre} (${items.length})',
            style: const TextStyle(color: C.navSel, fontWeight: FontWeight.w700)),
      ));
      for (final r in items) {
        grupos.add(FilaReparacion(r, largo: true, onTap: () => abrirOrden(context, r)));
      }
    }
    return [
      _grande('Reparaciones asignadas', app.enTaller),
      _stats([
        (app.nDiagnostico, 'Diagnóstico'),
        (app.nReparando, 'Reparando'),
        (app.nListos, 'Listos'),
      ]),
      _titulo('Diagnósticos pendientes'),
      _info('$pendientes por registrar', 'Toca para abrir los diagnósticos',
          onTap: () => _ir(context, const DiagnosticosScreen())),
      Boton('Registrar diagnóstico', () => _ir(context, const DiagnosticosScreen())),
      Boton('Actualizar reparación', () => _ir(context, const ReparacionesScreen()),
          secundario: true),
      _titulo('Citas de hoy'),
      if (citasHoy.isEmpty) _vacia('No hay citas hoy') else ...citasHoy.map(_cita),
      _titulo('Reparaciones por etapa'),
      if (grupos.isEmpty) _vacia('No tienes reparaciones asignadas') else ...grupos,
    ];
  }

  // ---------------- ADMIN ----------------
  List<Widget> _admin(BuildContext context) {
    final ahora = ahoraMx();
    final prox = app.citasVisibles
        .where((c) => c.estado == EstadoCita.agendada && c.fechaHora.isAfter(ahora))
        .toList();
    final cotSol = app.cotizacionesVisibles
        .where((q) => q.estado == EstadoCotizacion.solicitada)
        .length;
    final recientes = [...app.visibles]
      ..sort((a, b) => b.fechaIngreso.compareTo(a.fechaIngreso));
    return [
      if (app.servicios.isEmpty || app.tecnicos.isEmpty)
        const Tarjeta(
          child: Text(
              'Para empezar: 1) crea tus Servicios, 2) crea tus Técnicos, 3) registra clientes en Perfil → Clientes y 4) da de alta la primera reparación.',
              style: TextStyle(color: C.tenue)),
        ),
      _grande('Reparaciones pendientes', app.enTaller),
      _stats([
        (app.nDiagnostico, 'Diagnóstico'),
        (app.nReparando, 'Reparando'),
        (app.nListos, 'Listos'),
      ]),
      _stats([(prox.length, 'Citas próximas'), (cotSol, 'Cotizaciones solicitadas')]),
      _titulo('Accesos'),
      Boton('+ Alta de reparación', () => _ir(context, const AltaReparacionScreen())),
      Boton('Servicios', () => _ir(context, const ServiciosScreen()), secundario: true),
      Boton('Técnicos', () => _ir(context, const TecnicosScreen()), secundario: true),
      Boton('Reparaciones', () => _ir(context, const ReparacionesScreen()), secundario: true),
      _titulo('Próximas citas'),
      if (prox.isEmpty) _vacia('No hay citas próximas') else ...prox.take(3).map(_cita),
      _titulo('Recientes'),
      if (recientes.isEmpty) _vacia('Aún no hay reparaciones registradas'),
      for (final r in recientes.take(3))
        FilaReparacion(r, largo: true, onTap: () => abrirOrden(context, r)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final nombre = (app.usuario?.nombre ?? '').split(' ').first;
        final hijos = switch (app.rol) {
          Rol.cliente => _cliente(context),
          Rol.tecnico => _tecnico(context),
          Rol.admin => _admin(context),
        };
        return Pantalla(
          cabecera: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Align(alignment: Alignment.centerLeft, child: const Logo(tam: 64)),
          ),
          titulo: 'Hola, $nombre',
          sub: app.rol.nombre,
          hijos: hijos,
        );
      },
    );
  }
}