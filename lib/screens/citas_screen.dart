import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/cita.dart';
import '../models/equipo.dart';
import '../models/rol.dart';

class CitasScreen extends StatefulWidget {
  const CitasScreen({super.key});
  @override
  State<CitasScreen> createState() => _CitasScreenState();
}

class _CitasScreenState extends State<CitasScreen> {
  EstadoCita? _estado;
  DateTime? _dia;

  Future<void> _elegirDia() async {
    final h = soloDia(ahoraMx());
    final d = await showDatePicker(
      context: context,
      initialDate: _dia ?? h,
      firstDate: h.subtract(const Duration(days: 365)),
      lastDate: h.add(const Duration(days: 365)),
    );
    if (d != null && mounted) setState(() => _dia = d);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final lista = app.citasVisibles
            .where((c) =>
                (_estado == null || c.estado == _estado) &&
                (_dia == null || mismoDia(c.fechaHora, _dia!)))
            .toList();
        final staff = app.rol.esAdmin || !app.rol.agendarCitas;
        return Pantalla(
          titulo: 'Citas',
          hijos: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              Pildora('Todas', _estado == null, () => setState(() => _estado = null)),
              for (final e in EstadoCita.values)
                Pildora(e.nombre, _estado == e, () => setState(() => _estado = e)),
            ]),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              Pildora(_dia == null ? 'Filtrar por fecha' : 'Fecha: ${fecha(_dia!)}',
                  _dia != null, _elegirDia),
              if (_dia != null) Pildora('Quitar fecha', false, () => setState(() => _dia = null)),
            ]),
            const SizedBox(height: 16),
            if (lista.isEmpty)
              const Vacio('No hay citas con esos filtros', icono: Icons.event_busy),
            for (final c in lista)
              Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                onTap: app.rol.agendarCitas
                    ? () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => CitaFormScreen(cita: c)))
                    : null,
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${c.equipo.marca} ${c.equipo.modelo}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(
                          staff
                              ? '${c.cliente.nombre} · ${fecha(c.fechaHora)} · ${horaTxt(c.fechaHora)}'
                              : '${fecha(c.fechaHora)} · ${horaTxt(c.fechaHora)}',
                          style: const TextStyle(color: C.tenue)),
                    ]),
                  ),
                  ChipEstado(c.estado.nombre),
                ]),
              ),
          ],
          abajo: app.rol.agendarCitas
              ? Boton('+ Agendar cita', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CitaFormScreen())))
              : null,
        );
      },
    );
  }
}

class CitaFormScreen extends StatefulWidget {
  final Equipo? equipo;
  final Cita? cita; // con valor = reprogramar / cancelar
  const CitaFormScreen({super.key, this.equipo, this.cita});
  @override
  State<CitaFormScreen> createState() => _CitaFormScreenState();
}

class _CitaFormScreenState extends State<CitaFormScreen> {
  Equipo? _equipo;
  DateTime? _dia;
  int? _hora;
  String? _eEquipo, _eDia, _eHora;

  bool get _editando => widget.cita != null;

  @override
  void initState() {
    super.initState();
    _equipo = widget.cita?.equipo ?? widget.equipo;
    if (widget.cita != null) {
      _dia = soloDia(widget.cita!.fechaHora);
      _hora = widget.cita!.fechaHora.hour;
    }
  }

  void _guardar() {
    setState(() {
      _eEquipo = _equipo == null ? 'Elige el equipo' : null;
      _eDia = _dia == null ? 'Elige la fecha' : null;
      _eHora = _hora == null ? 'Elige un horario disponible' : null;
    });
    if (_eEquipo != null || _eDia != null || _eHora != null) return;
    final dt = DateTime(_dia!.year, _dia!.month, _dia!.day, _hora!);
    final err = _editando
        ? app.reprogramarCita(widget.cita!, dt)
        : app.agendarCita(_equipo!, dt);
    if (err != null) {
      aviso(context, err);
      return;
    }
    aviso(context, _editando ? 'Cita reprogramada' : 'Cita agendada');
    Navigator.pop(context);
  }

  Future<void> _cancelar() async {
    final ok = await confirmar(context, 'Cancelar cita', '¿Seguro que quieres cancelar esta cita?',
        boton: 'Sí, cancelar', volver: 'Volver');
    if (!ok || !mounted) return;
    final err = app.cancelarCita(widget.cita!);
    if (err != null) {
      aviso(context, err);
      return;
    }
    aviso(context, 'Cita cancelada');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editable = !_editando || widget.cita!.estado == EstadoCita.agendada;
    final hoy = soloDia(ahoraMx());
    final libres = _dia == null ? <int>[] : app.horasLibres(_dia!, ignorar: widget.cita);
    final equipos = app.equiposVisibles;

    return Pantalla(
      sup: _editando ? 'Reprogramar' : 'Nueva',
      titulo: 'Cita',
      hijos: [
        if (_editando)
          Tarjeta(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${_equipo!.marca} ${_equipo!.modelo}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              Text('Actual: ${fecha(widget.cita!.fechaHora)} · ${horaTxt(widget.cita!.fechaHora)}',
                  style: const TextStyle(color: C.tenue)),
              const SizedBox(height: 6),
              ChipEstado(widget.cita!.estado.nombre),
            ]),
          )
        else if (equipos.isEmpty)
          const Tarjeta(
            child: Text('Primero registra un equipo para poder agendar una cita.',
                style: TextStyle(color: C.tenue)),
          )
        else
          Desplegable<Equipo>(
            'Equipo',
            _equipo,
            [
              for (final e in equipos)
                DropdownMenuItem(value: e, child: Text('${e.marca} ${e.modelo}')),
            ],
            (v) => setState(() => _equipo = v),
            error: _eEquipo,
          ),
        if (editable) ...[
          CampoFecha(
            'Fecha',
            _dia,
            (d) => setState(() {
              _dia = d;
              _hora = null;
            }),
            primera: hoy,
            ultima: hoy.add(const Duration(days: 90)),
            permitido: (d) => d.weekday != DateTime.sunday,
            error: _eDia,
          ),
          const Text('Horario disponible',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 8),
          if (_dia == null)
            const Text('Elige primero la fecha', style: TextStyle(color: C.tenue))
          else if (libres.isEmpty)
            const Text('No hay horarios disponibles ese día',
                style: TextStyle(color: C.tenue))
          else
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final h in libres)
                Pildora('$h:00', _hora == h, () => setState(() => _hora = h)),
            ]),
          if (_eHora != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(_eHora!, style: const TextStyle(color: C.rojo, fontSize: 12)),
            ),
                    const SizedBox(height: 12),
          const Tarjeta(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Text(
                'Horario del taller: lunes a sábado, de 9:00 a 18:00. Solo puede haber una cita por hora y se puede cancelar o reprogramar hasta 2 horas antes.',
                style: TextStyle(color: C.tenue)),
          ),
        ] else
          const Tarjeta(
            child: Text('Esta cita ya no se puede modificar.',
                style: TextStyle(color: C.tenue)),
          ),
      ],
      abajo: editable
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              Boton(_editando ? 'Reprogramar cita' : 'Agendar cita', _guardar),
              if (_editando) Boton('Cancelar cita', _cancelar, peligro: true),
            ])
          : null,
    );
  }
}