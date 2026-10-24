class Servicio {
  final int idServicio;
  String nombre, categoria, tiempoEstimado;
  double precioBase;

  Servicio({
    required this.idServicio,
    required this.nombre,
    required this.categoria,
    required this.precioBase,
    required this.tiempoEstimado,
  });

  String consultarCatalogo() => '$nombre ($categoria) · desde \$${precioBase.round()}';
}