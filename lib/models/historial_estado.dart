import 'etapa.dart';
import 'notificacion.dart';

class HistorialEstado {
  final int idHistorial;
  final Etapa etapa;
  DateTime fechaHora;
  String comentario;
  Notificacion? notificacion; // HistorialEstado 1 — genera — 0..1 Notificacion

  HistorialEstado({
    required this.idHistorial,
    required this.etapa,
    required this.fechaHora,
    this.comentario = '',
  });

  void registrar() => fechaHora = DateTime.now();

  Notificacion generarNotificacion(String detalle) {
    final (msg, tipo) = switch (etapa) {
      Etapa.recibido => ('Equipo recibido', 'info'),
      Etapa.enDiagnostico => ('Diagnóstico en proceso', 'info'),
      Etapa.enReparacion => ('Reparación en curso', 'aviso'),
      Etapa.enControlCalidad => ('En control de calidad', 'aviso'),
      Etapa.listoParaEntrega => ('Equipo listo para entrega', 'ok'),
      Etapa.entregado => ('Equipo entregado', 'ok'),
    };
    final n = Notificacion(mensaje: msg, detalle: detalle, tipo: tipo)..enviar();
    notificacion = n;
    return n;
  }
}