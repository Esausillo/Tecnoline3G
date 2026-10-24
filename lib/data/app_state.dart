import 'package:flutter/foundation.dart';
import '../models/cliente.dart';
import '../models/cotizacion.dart';
import '../models/equipo.dart';
import '../models/etapa.dart';
import '../models/notificacion.dart';
import '../models/reparacion.dart';
import '../models/repuesto.dart';
import '../models/servicio.dart';
import '../models/tecnico.dart';
import '../models/rol.dart';
import '../models/usuario.dart';


final app = AppState();

class AppState extends ChangeNotifier {
  static final AppState _i = AppState._();
  factory AppState() => _i;
  AppState._() {
    _seed();
  }

  final List<Cliente> clientes = [];
  final List<Equipo> equipos = [];
  final List<Reparacion> reparaciones = [];
  final List<Tecnico> tecnicos = [];
  final List<Servicio> servicios = [];
  final List<Cotizacion> cotizaciones = [];
  final List<Notificacion> notificaciones = [];
  final List<Repuesto> repuestos = [];

  // ---------- Sesión y roles ----------
  final List<Usuario> usuarios = []; // admin y técnicos
  Usuario? usuario;

  /// Sin sesión se asume el rol de menor privilegio (cliente).
  Rol get rol => usuario?.rol ?? Rol.cliente;

  /// Devuelve null si el login es correcto, o el mensaje de error.
  String? login(String correo, String pass) {
    final c = correo.trim().toLowerCase();

    for (final u in usuarios) {
      if (u.correo.toLowerCase() == c) {
        if (u.contrasena != pass) return 'Contraseña incorrecta';
        usuario = u;
        notifyListeners();
        return null;
      }
    }
    for (final cl in clientes) {
      if (cl.correo.isNotEmpty && cl.correo.toLowerCase() == c) {
        if (!cl.iniciarSesion(cl.correo, pass)) return 'Contraseña incorrecta';
        usuario = Usuario.deCliente(cl);
        notifyListeners();
        return null;
      }
    }
    return 'Correo no registrado';
  }

  void cerrarSesion() {
    usuario?.cliente?.cerrarSesion();
    usuario = null;
    notifyListeners();
  }

  /// Reparaciones que el usuario actual tiene permitido ver.
  List<Reparacion> get visibles => switch (rol) {
        Rol.admin => reparaciones,
        Rol.tecnico =>
          reparaciones.where((r) => r.tecnico == usuario?.tecnico).toList(),
        Rol.cliente =>
          reparaciones.where((r) => r.cliente == usuario?.cliente).toList(),
      };

  // ---------- Contadores del inicio (según lo que el rol puede ver) ----------
  int get enTaller =>
      visibles.where((r) => r.estatusActual != Etapa.entregado).length;
  int get nDiagnostico =>
      visibles.where((r) => r.estatusActual == Etapa.enDiagnostico).length;
  int get nReparando => visibles
      .where((r) =>
          r.estatusActual == Etapa.enReparacion ||
          r.estatusActual == Etapa.enControlCalidad)
      .length;
  int get nListos =>
      visibles.where((r) => r.estatusActual == Etapa.listoParaEntrega).length;

  // ---------- Consultas ----------
    Reparacion? buscarFolio(String f) {
    final x = f.trim().toUpperCase();
    for (final r in reparaciones) {
      if (r.folio == x) {
        if (usuario?.rol == Rol.cliente && r.cliente != usuario!.cliente) return null;
        return r;
      }
    }
    return null;
  }

  List<Reparacion> reparacionesDe(Cliente c) =>
      reparaciones.where((r) => r.equipo.cliente == c).toList()
        ..sort((a, b) => b.folio.compareTo(a.folio));

  String siguienteFolio() {
    var max = 0;
    for (final r in reparaciones) {
      final n = int.tryParse(r.folio.replaceAll('TL-', '')) ?? 0;
      if (n > max) max = n;
    }
    return 'TL-${(max + 1).toString().padLeft(4, '0')}';
  }

  // ---------- Acciones ----------
  Cliente agregarCliente(String nombre, String telefono) {
    final c = Cliente(idCliente: clientes.length + 1, nombre: nombre, telefono: telefono)
      ..registrarse();
    clientes.add(c);
    notifyListeners();
    return c;
  }

  Cliente _clientePorNombre(String nombre) {
    for (final c in clientes) {
      if (c.nombre.toLowerCase() == nombre.toLowerCase()) return c;
    }
    final c = Cliente(idCliente: clientes.length + 1, nombre: nombre)..registrarse();
    clientes.add(c);
    return c;
  }

  Reparacion registrarEquipo({
    required String cliente,
    required String tipo,
    required String marcaModelo,
    required String imei,
    required String falla,
    required String accesorios,
  }) {
    final c = _clientePorNombre(cliente);
    final partes = marcaModelo.trim().split(RegExp(r'\s+'));
    final e = Equipo(
      idEquipo: equipos.length + 1,
      tipo: tipo,
      marca: partes.first,
      modelo: partes.length > 1 ? partes.sublist(1).join(' ') : partes.first,
      descripcionFalla: falla,
      cliente: c,
      imei: imei,
      accesorios: accesorios,
    );
    c.equipos.add(e);
    equipos.add(e);
    final ahora = DateTime.now();
    final r = Reparacion(
      folio: siguienteFolio(),
      fechaIngreso: ahora,
      fechaEstimadaEntrega: ahora.add(const Duration(days: 3)),
      equipo: e,
      tecnico: tecnicos.first,
      detalles: falla,
      asunto: falla.length > 24 ? falla.substring(0, 24) : falla,
      repuesto: 'Por definir',
    );
    r.cambiarEstatus(Etapa.recibido);
    reparaciones.add(r);
    notificaciones.insert(
        0,
        Notificacion(
            mensaje: 'Nueva orden asignada',
            detalle: '${r.folio} · ${tecnicos.first.nombre}',
            tipo: 'aviso'));
    notifyListeners();
    return r;
  }

  void cambiarEstatus(Reparacion r, Etapa e,
      {String comentario = '', bool cotizacion = false}) {
    r.cotizacionPendiente = cotizacion && e == Etapa.enDiagnostico;
    if (r.cotizacionPendiente && r.cotizacion == null) {
      r.cotizacion = _crearCotizacion(r);
      r.costoTotal = r.cotizacion!.costoMax;
    }
    notificaciones.insert(0, r.cambiarEstatus(e, comentario: comentario));
    notifyListeners();
  }

  void aprobarCotizacion(Reparacion r) {
    r.cotizacionAprobada = true;
    r.costoTotal = r.cotizacion?.costoMax ?? r.costoTotal;
    cambiarEstatus(r, Etapa.enReparacion, comentario: 'Cotización aprobada por el cliente');
  }

  void rechazarCotizacion(Reparacion r) {
    r.cotizacionAprobada = false;
    cambiarEstatus(r, Etapa.enDiagnostico, comentario: 'Cotización rechazada por el cliente');
  }

  void registrarEntrega(Reparacion r) {
    r.anticipo = r.costoTotal; // se cobra el saldo completo
    cambiarEstatus(r, Etapa.entregado, comentario: 'Equipo entregado y cobrado');
  }

  void agregarRepuesto(String nombre, int stock) {
    repuestos.add(Repuesto(nombre: nombre, stock: stock));
    notifyListeners();
  }

  void marcarLeida(Notificacion n) {
    n.marcarLeida();
    notifyListeners();
  }

  Cotizacion _crearCotizacion(Reparacion r) {
    final s = servicios.firstWhere((s) => s.categoria == r.equipo.tipo,
        orElse: () => servicios.first);
    final c = Cotizacion(
      idCotizacion: cotizaciones.length + 1,
      tipoEquipo: r.equipo.tipo,
      categoriaFalla: r.asunto,
      descripcion: r.equipo.descripcionFalla,
      servicio: s,
      cliente: r.cliente,
    )
      ..calcularEstimado()
      ..solicitar();
    cotizaciones.add(c);
    return c;
  }

  // ---------- Datos de ejemplo ----------
  Reparacion _nueva(
    String folio,
    Cliente c,
    String tipo,
    String marca,
    String modelo,
    String falla,
    String asunto,
    String detalles,
    String repuesto,
    Etapa etapa, {
    double costo = 0,
    double anticipo = 0,
    int dias = 0,
    String imei = '',
    String acc = '',
    String nota = '',
  }) {
    final e = Equipo(
      idEquipo: equipos.length + 1,
      tipo: tipo,
      marca: marca,
      modelo: modelo,
      descripcionFalla: falla,
      cliente: c,
      imei: imei,
      accesorios: acc,
    );
    c.equipos.add(e);
    equipos.add(e);
    final ingreso = DateTime.now().subtract(Duration(days: dias));
    final r = Reparacion(
      folio: folio,
      fechaIngreso: ingreso,
      fechaEstimadaEntrega: ingreso.add(const Duration(days: 3)),
      equipo: e,
      tecnico: tecnicos.first,
      costoTotal: costo,
      anticipo: anticipo,
      detalles: detalles,
      asunto: asunto,
      repuesto: repuesto,
      notaTecnico: nota,
    );
    r.cambiarEstatus(Etapa.recibido);
    if (etapa != Etapa.recibido) r.cambiarEstatus(etapa);
    reparaciones.add(r);
    return r;
  }

  void _seed() {
    tecnicos.add(Tecnico(idTecnico: 1, nombre: 'Carlos Méndez', especialidad: 'Celulares y laptops'));

    servicios.addAll([
      Servicio(idServicio: 1, nombre: 'Cambio de pantalla', categoria: 'Celular', precioBase: 900, tiempoEstimado: '1 día'),
      Servicio(idServicio: 2, nombre: 'Diagnóstico y reparación', categoria: 'Laptop', precioBase: 1100, tiempoEstimado: '3 días'),
      Servicio(idServicio: 3, nombre: 'Limpieza y mantenimiento', categoria: 'PC', precioBase: 350, tiempoEstimado: '1 día'),
      Servicio(idServicio: 4, nombre: 'Reparación de puerto de carga', categoria: 'Tablet', precioBase: 450, tiempoEstimado: '2 días'),
    ]);

    Cliente cli(String n, String t) {
      final c = Cliente(idCliente: clientes.length + 1, nombre: n, telefono: t)..registrarse();
      clientes.add(c);
      return c;
    }

    final ana = cli('Ana Pérez', '418 100 0001');
    final luis = cli('Luis Ruiz', '418 100 0002');
    final marta = cli('Marta Gil', '418 100 0003');
    final pedro = cli('Pedro Soto', '418 100 0004');
    final rosa = cli('Rosa Vega', '418 100 0005');
        ana.correo = 'ana@correo.com';
    ana.usuario = 'ana';
    ana.contrasena = 'cliente123';
    luis.correo = 'luis@correo.com';
    luis.usuario = 'luis';
    luis.contrasena = 'cliente123';

    _nueva('TL-0245', ana, 'Celular', 'Apple', 'iPhone 12', 'Pantalla rota', 'Pantalla',
        'Cambio de pantalla', 'Pantalla OLED', Etapa.enReparacion,
        costo: 1800, anticipo: 500, dias: 1, imei: '356938035643809', acc: 'Cargador, funda',
        nota: 'Pantalla instalada, probando táctil');
    _nueva('TL-0190', ana, 'Celular', 'Apple', 'iPhone 12', 'Batería degradada', 'Batería',
        'Cambio de batería', 'Batería', Etapa.entregado, costo: 650, anticipo: 650, dias: 60);
    _nueva('TL-0121', ana, 'Laptop', 'HP', 'Laptop', 'Sobrecalentamiento', 'Limpieza',
        'Limpieza interna', 'Pasta térmica', Etapa.entregado, costo: 300, anticipo: 300, dias: 120);

    final r244 = _nueva('TL-0244', luis, 'Laptop', 'HP', 'Laptop HP', 'No enciende', 'No enciende',
        'Diagnóstico de placa', 'Placa / repuesto', Etapa.enDiagnostico, dias: 2);
    r244.cotizacion = _crearCotizacion(r244);
    r244.costoTotal = r244.cotizacion!.costoMax;
    r244.cotizacionPendiente = true;

    _nueva('TL-0243', marta, 'Celular', 'Samsung', 'Galaxy A32', 'Batería inflada', 'Batería',
        'Cambio de batería', 'Batería Galaxy A32', Etapa.listoParaEntrega,
        costo: 550, anticipo: 200, dias: 3);
    _nueva('TL-0170', marta, 'Celular', 'Motorola', 'Moto G', 'Puerto dañado', 'Puerto',
        'Cambio de puerto', 'Puerto USB-C', Etapa.entregado, costo: 400, anticipo: 400, dias: 90);

    _nueva('TL-0242', pedro, 'PC', 'Genérica', 'PC de escritorio', 'Lenta', 'Lenta',
        'Limpieza interna', 'SSD 240 GB', Etapa.enDiagnostico, dias: 4);
    _nueva('TL-0241', rosa, 'Tablet', 'Lenovo', 'Tablet', 'Puerto de carga', 'Puerto de carga',
        'Cambio de puerto de carga', 'Puerto USB-C', Etapa.enReparacion,
        costo: 450, anticipo: 100, dias: 5);

    repuestos.addAll([
      Repuesto(nombre: 'Pantalla iPhone 12', stock: 2),
      Repuesto(nombre: 'Batería Galaxy A32', stock: 8),
      Repuesto(nombre: 'SSD 240 GB', stock: 6),
      Repuesto(nombre: 'Puerto USB-C', stock: 1),
    ]);

    final ahora = DateTime.now();
    notificaciones.addAll([
      Notificacion(mensaje: 'Cotización aprobada', detalle: 'TL-0244 · Luis Ruiz', tipo: 'info',
          fechaEnvio: ahora.subtract(const Duration(minutes: 5))),
      Notificacion(mensaje: 'Equipo listo para entrega', detalle: 'TL-0243 · Marta Gil', tipo: 'ok',
          fechaEnvio: ahora.subtract(const Duration(hours: 1))),
      Notificacion(mensaje: 'Repuesto con stock bajo', detalle: 'Pantalla iPhone 12', tipo: 'alerta',
          fechaEnvio: ahora.subtract(const Duration(hours: 26))),
      Notificacion(mensaje: 'Nueva orden asignada', detalle: 'TL-0246 · Técnico', tipo: 'aviso',
          fechaEnvio: ahora.subtract(const Duration(hours: 27))),
    ]
    );
        // Segundo técnico y usuarios del sistema
    tecnicos.add(Tecnico(idTecnico: 2, nombre: 'Laura Ríos', especialidad: 'PC y tablets'));
    for (final r in reparaciones) {
      if (['TL-0244', 'TL-0242', 'TL-0241'].contains(r.folio)) r.tecnico = tecnicos[1];
    }
    usuarios.addAll([
      Usuario(nombre: 'Administrador', correo: 'admin@tecnoline.com', contrasena: 'admin123', rol: Rol.admin),
      Usuario(nombre: 'Carlos Méndez', correo: 'carlos@tecnoline.com', contrasena: 'tecnico123', rol: Rol.tecnico, tecnico: tecnicos[0]),
      Usuario(nombre: 'Laura Ríos', correo: 'laura@tecnoline.com', contrasena: 'tecnico123', rol: Rol.tecnico, tecnico: tecnicos[1]),
    ]);
  }
}