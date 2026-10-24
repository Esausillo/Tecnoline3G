import 'cita.dart';
import 'cliente.dart';

class Equipo {
  final int idEquipo;
  String tipo, marca, modelo, descripcionFalla;
  // Extras que piden las pantallas (IMEI y accesorios):
  String imei, accesorios;
  final Cliente cliente;
  final List<Cita> citas = []; // Equipo 1 — se recibe en — 0..* Cita

  Equipo({
    required this.idEquipo,
    required this.tipo,
    required this.marca,
    required this.modelo,
    required this.descripcionFalla,
    required this.cliente,
    this.imei = '',
    this.accesorios = '',
  });

  String obtenerDetalle() => '$marca $modelo — $descripcionFalla';
}