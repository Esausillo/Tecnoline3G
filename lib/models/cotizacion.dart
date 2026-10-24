import 'cliente.dart';
import 'servicio.dart';

class Cotizacion {
  final int idCotizacion;
  String tipoEquipo, categoriaFalla, descripcion, tiempoEstimado;
  double costoMin, costoMax;
  DateTime fecha;
  final Servicio servicio; // Cotizacion 0..* — cotiza — 1 Servicio
  final Cliente cliente; // Cliente 1 — solicita — 0..* Cotizacion
  bool solicitada = false;

  Cotizacion({
    required this.idCotizacion,
    required this.tipoEquipo,
    required this.categoriaFalla,
    required this.descripcion,
    required this.servicio,
    required this.cliente,
  })  : costoMin = 0,
        costoMax = 0,
        tiempoEstimado = '',
        fecha = DateTime.now();

  void calcularEstimado() {
    costoMin = servicio.precioBase;
    costoMax = servicio.precioBase * 1.5;
    tiempoEstimado = servicio.tiempoEstimado;
  }

  void solicitar() {
    solicitada = true;
    fecha = DateTime.now();
  }
}