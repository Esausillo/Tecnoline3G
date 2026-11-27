import '../core/fechas.dart';
import 'cliente.dart';
import 'equipo.dart';
import 'etapa.dart';
import 'historial_estado.dart';
import 'notificacion.dart';
import 'servicio_aplicado.dart';
import 'tecnico.dart';

class Reparacion {
  final String folio;
  final DateTime fechaIngreso;
  DateTime fechaEstimadaEntrega;
  double costoTotal, anticipo;
  String detalles, asunto, repuesto, notaTecnico, diagnostico = '';
  bool cotizacionPendiente = false, cotizacionAprobada = false;
  bool activa = true; // se desactiva, no se borra
  // Para los reportes: lo que se cobró al entregar y cuándo.
  double cobradoEntrega = 0;
  DateTime? fechaEntrega;

  final Equipo equipo; // Equipo 1 — se repara en — 0..* Reparacion
  Tecnico tecnico; // Reparacion 0..* — atendida por — 1 Tecnico
  final List<ServicioAplicado> serviciosAplicados = [];
  final List<HistorialEstado> _historial = []; // Reparacion 1 — registra — 1..*
  Etapa _estatus = Etapa.recibido;

  Reparacion({
    required this.folio,
    required this.fechaIngreso,
    required this.fechaEstimadaEntrega,
    required this.equipo,
    required this.tecnico,
    this.costoTotal = 0,
    this.anticipo = 0,
    this.detalles = '',
    this.asunto = '',
    this.repuesto = 'Por definir',
    this.notaTecnico = '',
  });

  Cliente get cliente => equipo.cliente;
  String get titulo => '${equipo.modelo} · $asunto';
  Etapa get estatusActual => _estatus;

  /// Historial de solo lectura: no se puede editar ni eliminar.
  List<HistorialEstado> get historial => List.unmodifiable(_historial);

  /// Solo para cargar desde la base de datos.
  void restaurarHistorial(List<HistorialEstado> h, Etapa e) {
    _historial
      ..clear()
      ..addAll(h);
    _estatus = e;
  }

  double get totalServicios =>
      serviciosAplicados.fold(0.0, (s, x) => s + x.precioAplicado);

  bool puedePasarA(Etapa e) => _estatus.puedePasarA(e);

  /// Valida la transición, registra el historial y devuelve la notificación (si aplica).
  Notificacion? cambiarEstatus(Etapa nueva, {String comentario = ''}) {
    final valido = _historial.isEmpty ? nueva == Etapa.recibido : _estatus.puedePasarA(nueva);
    if (!valido) {
      throw StateError('Transición no permitida: ${_estatus.nombre} → ${nueva.nombre}');
    }
    _estatus = nueva;
    final h = HistorialEstado(
      idHistorial: _historial.length + 1,
      etapa: nueva,
      fechaHora: ahoraMx(),
      comentario: comentario,
    )..registrar();
    _historial.add(h);
    if (comentario.isNotEmpty) notaTecnico = comentario;
    return h.generarNotificacion(this);
  }

  Etapa consultarEstatus() => _estatus;

  /// Saldo = costo total − anticipo.
  double calcularSaldo() => costoTotal - anticipo;

  String etiqueta({bool largo = false}) => switch (_estatus) {
        Etapa.recibido => 'Recibido',
        Etapa.enDiagnostico => cotizacionPendiente ? 'Cotización' : 'Diagnóstico',
        Etapa.enReparacion => largo ? 'En reparación' : 'Reparando',
        Etapa.enControlCalidad => 'Control de calidad',
        Etapa.listoParaEntrega => 'Listo',
        Etapa.entregado => 'Entregado',
      };
}