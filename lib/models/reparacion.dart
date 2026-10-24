import 'cliente.dart';
import 'cotizacion.dart';
import 'equipo.dart';
import 'etapa.dart';
import 'historial_estado.dart';
import 'notificacion.dart';
import 'tecnico.dart';

class Reparacion {
  final String folio;
  final DateTime fechaIngreso;
  DateTime fechaEstimadaEntrega;
  Etapa estatusActual;
  double costoTotal, anticipo;
  String detalles;

  // Extras que usan las pantallas:
  String asunto, repuesto, notaTecnico;
  bool cotizacionPendiente, cotizacionAprobada;
  Cotizacion? cotizacion;

  final Equipo equipo; // Equipo 1 — se repara en — 0..* Reparacion
  Tecnico tecnico; // Reparacion 0..* — atendida por — 1 Tecnico
  final List<HistorialEstado> historial = []; // Reparacion 1 — registra — 1..*

  Reparacion({
    required this.folio,
    required this.fechaIngreso,
    required this.fechaEstimadaEntrega,
    required this.equipo,
    required this.tecnico,
    this.estatusActual = Etapa.recibido,
    this.costoTotal = 0,
    this.anticipo = 0,
    this.detalles = '',
    this.asunto = '',
    this.repuesto = '',
    this.notaTecnico = '',
    this.cotizacionPendiente = false,
    this.cotizacionAprobada = false,
  });

  Cliente get cliente => equipo.cliente;
  String get titulo => '${equipo.modelo} · $asunto';

  /// Cambia la etapa, registra el historial y devuelve la notificación generada.
  Notificacion cambiarEstatus(Etapa nueva, {String comentario = ''}) {
    estatusActual = nueva;
    final h = HistorialEstado(
      idHistorial: historial.length + 1,
      etapa: nueva,
      fechaHora: DateTime.now(),
      comentario: comentario,
    )..registrar();
    historial.add(h);
    if (comentario.isNotEmpty) notaTecnico = comentario;
    return h.generarNotificacion('$folio · ${cliente.nombre}');
  }

  Etapa consultarEstatus() => estatusActual;

  double calcularSaldo() => costoTotal - anticipo;

  String etiqueta({bool largo = false}) => switch (estatusActual) {
        Etapa.recibido => 'Recibido',
        Etapa.enDiagnostico => cotizacionPendiente ? 'Cotización' : 'Diagnóstico',
        Etapa.enReparacion => largo ? 'En reparación' : 'Reparando',
        Etapa.enControlCalidad => 'Control de calidad',
        Etapa.listoParaEntrega => 'Listo',
        Etapa.entregado => 'Entregado',
      };

  /// Paso activo en la línea de tiempo (0..4; 5 = todo completado).
  int get paso => switch (estatusActual) {
        Etapa.recibido => 0,
        Etapa.enDiagnostico => cotizacionPendiente ? 2 : 1,
        Etapa.enReparacion || Etapa.enControlCalidad => 3,
        Etapa.listoParaEntrega => 4,
        Etapa.entregado => 5,
      };
}