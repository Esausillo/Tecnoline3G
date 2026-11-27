import 'etapa.dart';
import 'notificacion.dart';
import 'reparacion.dart';

/// Registro inmutable de un cambio de etapa.
class HistorialEstado {
  final int idHistorial;
  final Etapa etapa;
  final DateTime fechaHora;
  final String comentario;
  bool _registrado = false;
  Notificacion? _notificacion; // HistorialEstado 1 — genera — 0..1 Notificacion

  HistorialEstado({
    required this.idHistorial,
    required this.etapa,
    required this.fechaHora,
    this.comentario = '',
  });

  bool get registrado => _registrado;
  Notificacion? get notificacion => _notificacion;

  void registrar() => _registrado = true;

  /// Respeta la preferencia del cliente: si desactivó avisos, no genera nada.
  Notificacion? generarNotificacion(Reparacion r) {
    if (!r.cliente.notificar) return null;
    final (msg, tipo) = switch (etapa) {
      Etapa.recibido => ('Equipo recibido', 'info'),
      Etapa.enDiagnostico => ('Diagnóstico en proceso', 'info'),
      Etapa.enReparacion => ('Reparación en curso', 'aviso'),
      Etapa.enControlCalidad => ('En control de calidad', 'aviso'),
      Etapa.listoParaEntrega => ('Equipo listo para entrega', 'ok'),
      Etapa.entregado => ('Equipo entregado', 'ok'),
    };
    return _notificacion = Notificacion(
      mensaje: msg,
      detalle: '${r.folio} · ${r.titulo}',
      tipo: tipo,
      reparacion: r,
      cliente: r.cliente,
    );
  }
}