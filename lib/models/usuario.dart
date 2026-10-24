import 'cliente.dart';
import 'rol.dart';
import 'tecnico.dart';

/// Extra (no está en el diagrama): representa a quien tiene la sesión abierta.
/// Para clientes la contraseña se valida con Cliente.iniciarSesion().
class Usuario {
  final String nombre, correo, contrasena;
  final Rol rol;
  final Tecnico? tecnico;
  final Cliente? cliente;

  Usuario({
    required this.nombre,
    required this.correo,
    required this.contrasena,
    required this.rol,
    this.tecnico,
    this.cliente,
  });

  factory Usuario.deCliente(Cliente c) => Usuario(
        nombre: c.nombre,
        correo: c.correo,
        contrasena: '',
        rol: Rol.cliente,
        cliente: c,
      );
}