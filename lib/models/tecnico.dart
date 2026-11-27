import 'etapa.dart';
import 'reparacion.dart';

class Tecnico {
  final int idTecnico;
  String nombre, especialidad;
  bool activo;

  Tecnico({
    required this.idTecnico,
    required this.nombre,
    required this.especialidad,
    this.activo = true,
  });

  void registrarDiagnostico(Reparacion r, String diagnostico) =>
      r.diagnostico = diagnostico;

  void actualizarEstatus(Reparacion r, Etapa etapa, {String comentario = ''}) =>
      r.cambiarEstatus(etapa, comentario: comentario);
}