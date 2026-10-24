class Notificacion {
  static int _sig = 1;
  final int idNotificacion = _sig++;
  String mensaje;
  DateTime fechaEnvio;
  bool leida;
  // Extras para pintar la pantalla:
  String detalle, tipo; // tipo: info | ok | alerta | aviso

  Notificacion({
    required this.mensaje,
    this.detalle = '',
    this.tipo = 'info',
    DateTime? fechaEnvio,
    this.leida = false,
  }) : fechaEnvio = fechaEnvio ?? DateTime.now();

  void enviar() => fechaEnvio = DateTime.now();
  void marcarLeida() => leida = true;

  String get hace {
    final d = DateTime.now().difference(fechaEnvio);
    if (d.inMinutes < 60) return 'Hace ${d.inMinutes < 1 ? 1 : d.inMinutes} min';
    if (d.inHours < 24) return 'Hace ${d.inHours} h';
    if (d.inDays < 2) return 'Ayer';
    return 'Hace ${d.inDays} d';
  }
}