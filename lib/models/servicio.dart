class Servicio {
  final int idServicio;
  String nombre, categoria;
  double precioBase;
  int tiempoDias; // unidad definida: días
  bool activo;

  Servicio({
    required this.idServicio,
    required this.nombre,
    required this.categoria,
    required this.precioBase,
    required this.tiempoDias,
    this.activo = true,
  });

  String get tiempoEstimado => tiempoDias == 1 ? '1 día' : '$tiempoDias días';

  String consultarCatalogo() =>
      '$nombre ($categoria) · desde \$${precioBase.round()} · $tiempoEstimado';
}