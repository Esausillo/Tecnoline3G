import '../core/seguridad.dart';
import 'equipo.dart';

class Cliente {
  final int idCliente;
  String nombre, telefono, correo, usuario;
  String _sal = '', _hash = '';
  bool activo = true;
  bool notificar = true; // preferencia: avisos por cambio de etapa
  bool registrado = false, sesionActiva = false;
  final List<Equipo> equipos = []; // Cliente 1 — posee — 0..* Equipo

  Cliente({
    required this.idCliente,
    required this.nombre,
    this.telefono = '',
    this.correo = '',
    this.usuario = '',
  });

  bool get tieneCuenta => _hash.isNotEmpty;
  String get sal => _sal;
  String get hash => _hash;

  void restaurarCredenciales(String sal, String hash) {
    _sal = sal;
    _hash = hash;
  }

  void establecerContrasena(String pass) {
    _sal = generarSal();
    _hash = hashPassword(pass, _sal);
  }

  bool verificarContrasena(String pass) =>
      tieneCuenta && hashPassword(pass, _sal) == _hash;

  void registrarse() => registrado = true;

  bool iniciarSesion(String usuarioOCorreo, String pass) {
    final k = usuarioOCorreo.trim().toLowerCase();
    sesionActiva = activo &&
        k.isNotEmpty &&
        (usuario.toLowerCase() == k || correo.toLowerCase() == k) &&
        verificarContrasena(pass);
    return sesionActiva;
  }

  void cerrarSesion() => sesionActiva = false;

  String get iniciales {
    final p = nombre.trim().split(' ').where((e) => e.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p[1][0] : '')).toUpperCase();
  }
}