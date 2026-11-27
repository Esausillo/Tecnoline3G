import '../core/fechas.dart';
import 'cliente.dart';
import 'servicio.dart';

enum EstadoCotizacion { solicitada, atendida }

extension EstadoCotizacionX on EstadoCotizacion {
  String get nombre =>
      this == EstadoCotizacion.solicitada ? 'Solicitada' : 'Atendida';
}

class Cotizacion {
  final int idCotizacion;
  String tipoEquipo, categoriaFalla, descripcion;
  double costoMin = 0, costoMax = 0;
  String tiempoEstimado = '';
  DateTime fecha;
  EstadoCotizacion estado = EstadoCotizacion.solicitada;
  final Servicio servicio; // Cotizacion 0..* — cotiza — 1 Servicio
  final Cliente cliente; // Cliente 1 — solicita — 0..* Cotizacion

  Cotizacion({
    required this.idCotizacion,
    required this.tipoEquipo,
    required this.categoriaFalla,
    required this.descripcion,
    required this.servicio,
    required this.cliente,
  }) : fecha = ahoraMx();

  /// Estimación orientativa y no vinculante.
  void calcularEstimado() {
    costoMin = servicio.precioBase;
    costoMax = servicio.precioBase * 1.5;
    tiempoEstimado = servicio.tiempoEstimado;
  }

  void solicitar() {
    estado = EstadoCotizacion.solicitada;
    fecha = ahoraMx();
  }
}