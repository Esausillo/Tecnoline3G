import 'servicio.dart';

/// Relación Reparacion–Servicio: guarda el precio aplicado y si fue recomendado.
class ServicioAplicado {
  final Servicio servicio;
  double precioAplicado;
  String detalle;
  final bool recomendado;

  ServicioAplicado({
    required this.servicio,
    double? precio,
    this.detalle = '',
    this.recomendado = false,
  }) : precioAplicado = precio ?? servicio.precioBase;
}