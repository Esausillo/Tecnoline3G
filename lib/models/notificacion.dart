import '../core/fechas.dart';
import 'cliente.dart';
import 'reparacion.dart';
import 'rol.dart';
import 'tecnico.dart';

class Notificacion {
  static int siguiente = 1;
  final int idNotificacion;
  String mensaje, detalle, tipo; // tipo: info | ok | alerta | aviso
  DateTime fechaEnvio;
  bool leida;
  final Reparacion? reparacion; // reparación relacionada
  // Destinatario (uno solo):
  final Cliente? cliente;
  final Tecnico? tecnico;
  final Rol? rol;

  Notificacion({
    int? id,
    required this.mensaje,
    this.detalle = '',
    this.tipo = 'info',
    this.reparacion,
    this.cliente,
    this.tecnico,
    this.rol,
    DateTime? fechaEnvio,
    this.leida = false,
  })  : idNotificacion = id ?? siguiente++,
        fechaEnvio = fechaEnvio ?? ahoraMx();

  void enviar() => fechaEnvio = ahoraMx();
  void marcarLeida() => leida = true;

  String get hace {
    final d = ahoraMx().difference(fechaEnvio);
    if (d.inMinutes < 60) return 'Hace ${d.inMinutes < 1 ? 1 : d.inMinutes} min';
    if (d.inHours < 24) return 'Hace ${d.inHours} h';
    if (d.inDays < 2) return 'Ayer';
    return 'Hace ${d.inDays} d';
  }
}