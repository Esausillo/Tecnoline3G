import 'equipo.dart';

class Cliente {
  final int idCliente;
  String nombre, telefono, correo, usuario, contrasena;
  final List<Equipo> equipos = []; // Cliente 1 — posee — 0..* Equipo
  bool registrado = false, sesionActiva = false;

  Cliente({
    required this.idCliente,
    required this.nombre,
    this.telefono = '',
    this.correo = '',
    this.usuario = '',
    this.contrasena = '',
  });

  void registrarse() => registrado = true;

  bool iniciarSesion(String usuarioOCorreo, String pass) {
    sesionActiva =
        (usuario == usuarioOCorreo || correo == usuarioOCorreo) && contrasena == pass;
    return sesionActiva;
  }

  void cerrarSesion() => sesionActiva = false;

  String get iniciales {
    final p = nombre.trim().split(' ').where((e) => e.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p[1][0] : '')).toUpperCase();
  }
}