import '../core/seguridad.dart';
import 'cliente.dart';
import 'rol.dart';
import 'tecnico.dart';

/// Quien tiene sesión. Admin y técnicos guardan sal y hash aquí;
/// para clientes la contraseña vive (con hash) en Cliente.
class Usuario {
  String nombre, correo, nombreUsuario;
  final Rol rol;
  final Tecnico? tecnico;
  final Cliente? cliente;
  String _sal = '', _hash = '';
  bool activo = true;

  Usuario({
    required this.nombre,
    required this.correo,
    required this.nombreUsuario,
    required String contrasena,
    required this.rol,
    this.tecnico,
  }) : cliente = null {
    cambiarContrasena(contrasena);
  }

  /// Reconstruye un usuario guardado en la base (sal y hash ya calculados).
  Usuario.restaurar({
    required this.nombre,
    required this.correo,
    required this.nombreUsuario,
    required this.rol,
    this.tecnico,
    required String sal,
    required String hash,
  }) : cliente = null {
    _sal = sal;
    _hash = hash;
  }

  Usuario.deCliente(Cliente c)
      : nombre = c.nombre,
        correo = c.correo,
        nombreUsuario = c.usuario,
        rol = Rol.cliente,
        tecnico = null,
        cliente = c;

  String get sal => _sal;
  String get hash => _hash;

  bool verificar(String pass) => cliente != null
      ? cliente!.verificarContrasena(pass)
      : hashPassword(pass, _sal) == _hash;

  void cambiarContrasena(String pass) {
    if (cliente != null) {
      cliente!.establecerContrasena(pass);
      return;
    }
    _sal = generarSal();
    _hash = hashPassword(pass, _sal);
  }
}