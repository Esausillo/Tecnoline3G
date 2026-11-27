enum Rol { admin, tecnico, cliente }

extension RolX on Rol {
  String get nombre => switch (this) {
        Rol.admin => 'Administrador',
        Rol.tecnico => 'Técnico',
        Rol.cliente => 'Cliente',
      };

  bool get esAdmin => this == Rol.admin;
  bool get verClientes => this == Rol.admin;
  bool get cobrar => this == Rol.admin;
  bool get verReportes => this == Rol.admin;
  bool get gestionarUsuarios => this == Rol.admin;
  bool get gestionarServicios => this == Rol.admin;
  bool get gestionarTecnicos => this == Rol.admin;
  bool get cambiarEstados => this != Rol.cliente;
  bool get altaReparacion => this != Rol.cliente;
  bool get verRepuestos => this != Rol.cliente;
  bool get verTareas => this != Rol.cliente;
  bool get solicitarCotizacion => this == Rol.cliente;
  bool get agendarCitas => this != Rol.tecnico;
}