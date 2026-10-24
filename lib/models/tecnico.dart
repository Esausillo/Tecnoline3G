import 'etapa.dart';
import 'reparacion.dart';

class Tecnico {
  final int idTecnico;
  String nombre, especialidad;

  Tecnico({required this.idTecnico, required this.nombre, required this.especialidad});

  void registrarDiagnostico(Reparacion r, String diagnostico) =>
      r.cambiarEstatus(Etapa.enDiagnostico, comentario: diagnostico);

  void actualizarEstatus(Reparacion r, Etapa etapa, {String comentario = ''}) =>
      r.cambiarEstatus(etapa, comentario: comentario);
}