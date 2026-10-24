class Cita {
  final int idCita;
  DateTime fechaHora;
  String estado;

  Cita({required this.idCita, required this.fechaHora, this.estado = 'Pendiente'});

  void agendar() => estado = 'Agendada';
  void cancelar() => estado = 'Cancelada';
}