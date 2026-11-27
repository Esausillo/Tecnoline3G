import '../core/fechas.dart';
import 'cliente.dart';
import 'equipo.dart';

enum EstadoCita { agendada, cancelada, completada }

extension EstadoCitaX on EstadoCita {
  String get nombre => switch (this) {
        EstadoCita.agendada => 'Agendada',
        EstadoCita.cancelada => 'Cancelada',
        EstadoCita.completada => 'Completada',
      };
}

class Cita {
  final int idCita;
  DateTime fechaHora;
  EstadoCita estado;
  final Equipo equipo;

  Cita({
    required this.idCita,
    required this.fechaHora,
    required this.equipo,
    this.estado = EstadoCita.agendada,
  });

  /// El cliente se deriva del equipo.
  Cliente get cliente => equipo.cliente;
  bool get futura => fechaHora.isAfter(ahoraMx());

  void agendar() => estado = EstadoCita.agendada;
  void cancelar() => estado = EstadoCita.cancelada;
  void reprogramar(DateTime nueva) {
    fechaHora = nueva;
    estado = EstadoCita.agendada;
  }
}