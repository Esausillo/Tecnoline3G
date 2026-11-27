import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/fechas.dart';
import '../core/seguridad.dart';
import '../models/cita.dart';
import '../models/cliente.dart';
import '../models/cotizacion.dart';
import '../models/equipo.dart';
import '../models/etapa.dart';
import '../models/notificacion.dart';
import '../models/reparacion.dart';
import '../models/repuesto.dart';
import '../models/rol.dart';
import '../models/servicio.dart';
import '../models/servicio_aplicado.dart';
import '../models/tecnico.dart';
import '../models/usuario.dart';
import 'db.dart';

final app = AppState();

class AppState extends ChangeNotifier {
  static final AppState _i = AppState._();
  factory AppState() => _i;
  AppState._();

  final Db _db = Db();
  bool listo = false;
  int _idCli = 0, _idEq = 0, _idCita = 0, _idCot = 0, _idSrv = 0, _idTec = 0;

  final List<Cliente> clientes = [];
  final List<Equipo> equipos = [];
  final List<Reparacion> reparaciones = [];
  final List<Tecnico> tecnicos = [];
  final List<Servicio> servicios = [];
  final List<Cotizacion> cotizaciones = [];
  final List<Cita> citas = [];
  final List<Notificacion> notificaciones = [];
  final List<Repuesto> repuestos = [];
  final List<Usuario> usuarios = []; // admin y técnicos

  // =====================================================================
  // BASE DE DATOS
  // =====================================================================
  static int _max(Iterable<int> l) => l.fold(0, (m, x) => x > m ? x : m);

  /// Abre la base de datos y carga todo a memoria.
  Future<void> iniciar() async {
    if (listo) return;
    final d = await _db.cargar();
    clientes..clear()..addAll(d.clientes);
    equipos..clear()..addAll(d.equipos);
    tecnicos..clear()..addAll(d.tecnicos);
    usuarios..clear()..addAll(d.usuarios);
    servicios..clear()..addAll(d.servicios);
    citas..clear()..addAll(d.citas);
    cotizaciones..clear()..addAll(d.cotizaciones);
    reparaciones..clear()..addAll(d.reparaciones);
    notificaciones..clear()..addAll(d.notificaciones);
    repuestos..clear()..addAll(d.repuestos);
    _idCli = _max(clientes.map((c) => c.idCliente));
    _idEq = _max(equipos.map((e) => e.idEquipo));
    _idCita = _max(citas.map((c) => c.idCita));
    _idCot = _max(cotizaciones.map((q) => q.idCotizacion));
    _idSrv = _max(servicios.map((s) => s.idServicio));
    _idTec = _max(tecnicos.map((t) => t.idTecnico));
    Notificacion.siguiente = _max(notificaciones.map((n) => n.idNotificacion)) + 1;
    listo = true;
    notifyListeners();
  }

  /// Guarda sin bloquear la pantalla; el orden de escritura se respeta.
  void _p(Future<void> f) {
    f.catchError((Object e) {
      debugPrint('Error de base de datos: $e');
    });
  }

  void _notif(Notificacion? n) {
    if (n == null) return;
    notificaciones.add(n);
    _p(_db.notificacion(n));
  }

  void _guardarCuenta(Usuario u) {
    final c = u.cliente;
    if (c != null) {
      _p(_db.cliente(c));
    } else {
      _p(_db.usuario(u));
    }
  }

  void _guardarRep(Reparacion r) => _p(_db.reparacion(r));

  void _guardarHistorial(Reparacion r) =>
      _p(_db.historial(r.folio, r.historial.last));

  // =====================================================================
  // SESIÓN Y CUENTAS
  // =====================================================================
  Usuario? usuario;
  static const _kSesion = 'sesion';

  Rol get rol => usuario?.rol ?? Rol.cliente;

  /// Sin administrador, la app pide configurar el taller (primer arranque).
  bool get hayAdmin => usuarios.any((u) => u.rol == Rol.admin);

  bool _cuentaActiva(Usuario u) =>
      u.activo && (u.tecnico?.activo ?? true) && (u.cliente?.activo ?? true);

  Usuario? _buscarCuenta(String id) {
    final k = id.trim().toLowerCase();
    if (k.isEmpty) return null;
    for (final u in usuarios) {
      if (u.correo.toLowerCase() == k || u.nombreUsuario.toLowerCase() == k) return u;
    }
    for (final c in clientes) {
      if (c.tieneCuenta &&
          (c.correo.toLowerCase() == k || c.usuario.toLowerCase() == k)) {
        return Usuario.deCliente(c);
      }
    }
    return null;
  }

  Future<void> _guardarSesion(String? k) async {
    try {
      final p = await SharedPreferences.getInstance();
      if (k == null) {
        await p.remove(_kSesion);
      } else {
        await p.setString(_kSesion, k);
      }
    } catch (_) {}
  }

  Future<void> restaurarSesion() async {
    try {
      final p = await SharedPreferences.getInstance();
      final k = p.getString(_kSesion);
      if (k == null) return;
      final u = _buscarCuenta(k);
      if (u != null && _cuentaActiva(u)) {
        u.cliente?.sesionActiva = true;
        usuario = u;
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Devuelve null si el login es correcto, o el mensaje de error.
  String? login(String id, String pass) {
    final u = _buscarCuenta(id);
    if (u == null) return 'Usuario o correo no registrado';
    if (!_cuentaActiva(u)) return 'Esta cuenta está desactivada';
    final c = u.cliente;
    final ok = c != null ? c.iniciarSesion(id, pass) : u.verificar(pass);
    if (!ok) return 'Contraseña incorrecta';
    usuario = u;
    _guardarSesion(u.correo);
    notifyListeners();
    return null;
  }

  void cerrarSesion() {
    usuario?.cliente?.cerrarSesion();
    usuario = null;
    _guardarSesion(null);
    notifyListeners();
  }

  /// Primer arranque: crea al administrador y entra con él.
  String? crearAdminInicial({
    required String nombre,
    required String correo,
    required String usuarioNombre,
    required String contrasena,
  }) {
    if (hayAdmin) return 'El taller ya está configurado';
    final e = _duplicado(correo, usuarioNombre);
    if (e != null) return e;
    final u = Usuario(
        nombre: nombre.trim(),
        correo: correo.trim(),
        nombreUsuario: usuarioNombre.trim(),
        contrasena: contrasena,
        rol: Rol.admin);
    usuarios.add(u);
    _p(_db.usuario(u));
    return login(correo, contrasena);
  }

  static String? validarContrasena(String p) {
    if (p.length < 8) return 'Mínimo 8 caracteres';
    if (!RegExp(r'[A-Za-z]').hasMatch(p) || !RegExp(r'\d').hasMatch(p)) {
      return 'Debe tener letras y números';
    }
    return null;
  }

  String? _duplicado(String correo, String nombreUsuario, {Cliente? ignorar}) {
    final co = correo.trim().toLowerCase(), us = nombreUsuario.trim().toLowerCase();
    for (final u in usuarios) {
      if (co.isNotEmpty && u.correo.toLowerCase() == co) return 'Ese correo ya está registrado';
      if (us.isNotEmpty && u.nombreUsuario.toLowerCase() == us) {
        return 'Ese nombre de usuario ya existe';
      }
    }
    for (final c in clientes) {
      if (c == ignorar) continue;
      if (co.isNotEmpty && c.correo.toLowerCase() == co) return 'Ese correo ya está registrado';
      if (us.isNotEmpty && c.usuario.toLowerCase() == us) {
        return 'Ese nombre de usuario ya existe';
      }
    }
    return null;
  }

  String? registrarCliente({
    required String nombre,
    required String telefono,
    required String correo,
    required String usuarioNombre,
    required String contrasena,
  }) {
    final e = _duplicado(correo, usuarioNombre);
    if (e != null) return e;
    final c = Cliente(
      idCliente: ++_idCli,
      nombre: nombre.trim(),
      telefono: telefono.trim(),
      correo: correo.trim(),
      usuario: usuarioNombre.trim(),
    )
      ..establecerContrasena(contrasena)
      ..registrarse();
    clientes.add(c);
    _p(_db.cliente(c));
    _notif(Notificacion(
        mensaje: 'Nuevo cliente registrado',
        detalle: c.nombre,
        tipo: 'info',
        rol: Rol.admin));
    notifyListeners();
    return null;
  }

  /// Recuperar acceso: avisa al administrador, que genera una contraseña temporal.
  void solicitarRecuperacion(String id) {
    final u = _buscarCuenta(id);
    if (u == null) return;
    _notif(Notificacion(
        mensaje: 'Solicitud de recuperación de acceso',
        detalle: '${u.nombre} · ${u.correo}',
        tipo: 'alerta',
        rol: Rol.admin));
    notifyListeners();
  }

  /// Solo administración: genera y guarda una contraseña temporal.
  String restablecerContrasena(Usuario u) {
    final t = contrasenaTemporal();
    u.cambiarContrasena(t);
    _guardarCuenta(u);
    return t;
  }

  String? cambiarContrasena(String actual, String nueva) {
    final u = usuario;
    if (u == null) return 'No hay sesión';
    if (!u.verificar(actual)) return 'La contraseña actual es incorrecta';
    final e = validarContrasena(nueva);
    if (e != null) return e;
    u.cambiarContrasena(nueva);
    _guardarCuenta(u);
    return null;
  }

  String? actualizarPerfil({
    required String nombre,
    required String telefono,
    required String correo,
    required String usuarioNombre,
  }) {
    final c = usuario?.cliente;
    if (c == null) return 'Solo los clientes pueden editar este perfil';
    final e = _duplicado(correo, usuarioNombre, ignorar: c);
    if (e != null) return e;
    c.nombre = nombre.trim();
    c.telefono = telefono.trim();
    c.correo = correo.trim();
    c.usuario = usuarioNombre.trim();
    usuario = Usuario.deCliente(c);
    _p(_db.cliente(c));
    _guardarSesion(c.correo);
    notifyListeners();
    return null;
  }

  void alternarNotificaciones(bool v) {
    final c = usuario?.cliente;
    if (c == null) return;
    c.notificar = v;
    _p(_db.cliente(c));
    notifyListeners();
  }

  /// "Eliminar cuenta": se desactiva y se conservan las reparaciones.
  void desactivarMiCuenta() {
    final c = usuario?.cliente;
    if (c != null) {
      c.activo = false;
      _p(_db.cliente(c));
    }
    cerrarSesion();
  }

  // =====================================================================
  // VISTAS SEGÚN ROL
  // =====================================================================
  List<Reparacion> get visibles {
    final act = reparaciones.where((r) => r.activa);
    return switch (rol) {
      Rol.admin => act.toList(),
      Rol.tecnico => act.where((r) => r.tecnico == usuario?.tecnico).toList(),
      Rol.cliente => act.where((r) => r.cliente == usuario?.cliente).toList(),
    };
  }

  List<Equipo> get equiposVisibles => switch (rol) {
        Rol.admin => equipos.where((e) => e.cliente.activo).toList(),
        Rol.tecnico => equipos
            .where((e) => reparaciones.any(
                (r) => r.equipo == e && r.activa && r.tecnico == usuario?.tecnico))
            .toList(),
        Rol.cliente => equipos.where((e) => e.cliente == usuario?.cliente).toList(),
      };

  List<Cita> get citasVisibles {
    final l = switch (rol) {
      Rol.cliente => citas.where((c) => c.cliente == usuario?.cliente).toList(),
      _ => citas.toList(),
    };
    l.sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
    return l;
  }

  List<Cotizacion> get cotizacionesVisibles {
    final l = rol == Rol.admin
        ? cotizaciones.toList()
        : cotizaciones.where((q) => q.cliente == usuario?.cliente).toList();
    l.sort((a, b) => b.fecha.compareTo(a.fecha));
    return l;
  }

  List<Notificacion> get notificacionesVisibles {
    final l = notificaciones.where((n) {
      return switch (rol) {
        Rol.admin => n.rol == Rol.admin,
        Rol.tecnico => n.tecnico != null && n.tecnico == usuario?.tecnico,
        Rol.cliente => n.cliente != null && n.cliente == usuario?.cliente,
      };
    }).toList();
    l.sort((a, b) => b.fechaEnvio.compareTo(a.fechaEnvio));
    return l;
  }

  List<Tecnico> get tecnicosActivos => tecnicos.where((t) => t.activo).toList();

  int asignadas(Tecnico t) =>
      reparaciones.where((r) => r.tecnico == t && r.activa).length;

  int get enTaller => visibles.where((r) => r.estatusActual != Etapa.entregado).length;
  int get nDiagnostico =>
      visibles.where((r) => r.estatusActual == Etapa.enDiagnostico).length;
  int get nReparando => visibles
      .where((r) =>
          r.estatusActual == Etapa.enReparacion ||
          r.estatusActual == Etapa.enControlCalidad)
      .length;
  int get nListos =>
      visibles.where((r) => r.estatusActual == Etapa.listoParaEntrega).length;

  // =====================================================================
  // CONSULTAS
  // =====================================================================
  Reparacion? buscarFolio(String f) {
    final x = f.trim().toUpperCase();
    for (final r in reparaciones) {
      if (r.folio == x && r.activa) {
        if (usuario?.rol == Rol.cliente && r.cliente != usuario!.cliente) return null;
        return r;
      }
    }
    return null;
  }

  List<Reparacion> reparacionesDe(Cliente c) =>
      reparaciones.where((r) => r.equipo.cliente == c).toList()
        ..sort((a, b) => b.folio.compareTo(a.folio));

  /// Folio único: máximo existente (incluidas desactivadas) + 1.
  String siguienteFolio() {
    var max = 0;
    for (final r in reparaciones) {
      final n = int.tryParse(r.folio.replaceAll('TL-', '')) ?? 0;
      if (n > max) max = n;
    }
    return 'TL-${(max + 1).toString().padLeft(4, '0')}';
  }

  // =====================================================================
  // CLIENTES
  // =====================================================================
  Cliente agregarCliente(String nombre, String telefono) {
    final c = Cliente(idCliente: ++_idCli, nombre: nombre, telefono: telefono)
      ..registrarse();
    clientes.add(c);
    _p(_db.cliente(c));
    notifyListeners();
    return c;
  }

  bool tieneHistorial(Cliente c) =>
      reparaciones.any((r) => r.cliente == c) ||
      cotizaciones.any((q) => q.cliente == c) ||
      citas.any((x) => x.cliente == c);

  /// true si se eliminó; false si solo se desactivó (tiene historial).
  bool retirarCliente(Cliente c) {
    if (tieneHistorial(c)) {
      c.activo = false;
      _p(_db.cliente(c));
      notifyListeners();
      return false;
    }
    equipos.removeWhere((e) => e.cliente == c);
    clientes.remove(c);
    _p(_db.borrarCliente(c.idCliente));
    notifyListeners();
    return true;
  }

  // =====================================================================
  // EQUIPOS
  // =====================================================================
  Equipo agregarEquipo({
    required Cliente cliente,
    required String tipo,
    required String marca,
    required String modelo,
    required String descripcion,
    String imei = '',
    String accesorios = '',
  }) {
    final e = Equipo(
      idEquipo: ++_idEq,
      tipo: tipo,
      marca: marca.trim(),
      modelo: modelo.trim(),
      descripcionFalla: descripcion.trim(),
      cliente: cliente,
      imei: imei.trim(),
      accesorios: accesorios.trim(),
    );
    cliente.equipos.add(e);
    equipos.add(e);
    _p(_db.equipo(e));
    notifyListeners();
    return e;
  }

  void editarEquipo(
    Equipo e, {
    required String tipo,
    required String marca,
    required String modelo,
    required String descripcion,
    String imei = '',
    String accesorios = '',
  }) {
    e.tipo = tipo;
    e.marca = marca.trim();
    e.modelo = modelo.trim();
    e.descripcionFalla = descripcion.trim();
    e.imei = imei.trim();
    e.accesorios = accesorios.trim();
    _p(_db.equipo(e));
    notifyListeners();
  }

  // =====================================================================
  // REPARACIONES
  // =====================================================================
  Reparacion altaReparacion({
    required Equipo equipo,
    required List<Servicio> servicios,
    required DateTime fechaEstimada,
    required Tecnico tecnico,
    required double precio,
    double anticipo = 0,
    String detalles = '',
  }) {
    final ahora = ahoraMx();
        final falla = equipo.descripcionFalla;
    final asunto = servicios.isNotEmpty
        ? servicios.first.nombre
        : (falla.length > 24 ? falla.substring(0, 24) : falla);
    final r = Reparacion(
      folio: siguienteFolio(),
      fechaIngreso: ahora,
      fechaEstimadaEntrega: fechaEstimada,
      equipo: equipo,
      tecnico: tecnico,
      costoTotal: precio,
      anticipo: anticipo,
      detalles: detalles.isEmpty ? equipo.descripcionFalla : detalles,
      asunto: asunto,
    );
    r.serviciosAplicados.addAll(servicios.map((s) => ServicioAplicado(servicio: s)));
    final n = r.cambiarEstatus(Etapa.recibido);
    reparaciones.add(r);
    _guardarRep(r);
    for (final s in r.serviciosAplicados) {
      _p(_db.servicioAplicado(r.folio, s));
    }
    _guardarHistorial(r);
    _notif(n);
    final det = '${r.folio} · ${r.titulo}';
    _notif(Notificacion(
        mensaje: 'Nueva orden asignada',
        detalle: det,
        tipo: 'aviso',
        reparacion: r,
        tecnico: tecnico));
    _notif(Notificacion(
        mensaje: 'Nueva reparación registrada',
        detalle: det,
        tipo: 'info',
        reparacion: r,
        rol: Rol.admin));
    notifyListeners();
    return r;
  }
  /// Técnico por defecto: el primero activo; si no hay, crea uno genérico.
  Tecnico tecnicoPorDefecto() {
    final act = tecnicosActivos;
    if (act.isNotEmpty) return act.first;
    final t = Tecnico(
        idTecnico: ++_idTec, nombre: 'Taller (sin asignar)', especialidad: 'General');
    tecnicos.add(t);
    _p(_db.tecnico(t));
    return t;
  }

  Cliente? clientePorTelefono(String tel) {
    final d = tel.replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) return null;
    for (final c in clientes) {
      if (c.activo && c.telefono.replaceAll(RegExp(r'\D'), '') == d) return c;
    }
    return null;
  }
  /// Registra cliente (si no existe), equipo y reparación en un solo paso.
  Reparacion altaRapida({
    required String nombre,
    required String telefono,
    required String tipo,
    required String marcaModelo,
    required String falla,
    required List<Servicio> servicios,
    required DateTime fechaEstimada,
    required double precio,
    Tecnico? tecnico,
    String imei = '',
    String accesorios = '',
    double anticipo = 0,
    String detalles = '',
  }) {
    final tel = telefono.replaceAll(RegExp(r'\D'), '');
    final cli = clientePorTelefono(tel) ?? agregarCliente(nombre.trim(), tel);
    final partes = marcaModelo.trim().split(RegExp(r'\s+'));
    final eq = agregarEquipo(
      cliente: cli,
      tipo: tipo,
      marca: partes.first,
      modelo: partes.length > 1 ? partes.sublist(1).join(' ') : partes.first,
      descripcion: falla,
      imei: imei,
      accesorios: accesorios,
    );
    return altaReparacion(
      equipo: eq,
      servicios: servicios,
      fechaEstimada: fechaEstimada,
      tecnico: tecnico ?? tecnicoPorDefecto(),
      precio: precio,
      anticipo: anticipo,
      detalles: detalles,
    );
  }
  String? cambiarEstatus(Reparacion r, Etapa e, {String comentario = ''}) {
    if (!r.puedePasarA(e)) {
      return 'No se puede pasar de "${r.estatusActual.nombre}" a "${e.nombre}"';
    }
    if (r.cotizacionPendiente && e == Etapa.enReparacion) {
      return 'El cliente aún no aprueba la cotización';
    }
    final n = r.cambiarEstatus(e, comentario: comentario);
    _guardarRep(r);
    _guardarHistorial(r);
    _notif(n);
    notifyListeners();
    return null;
  }

  void guardarDiagnostico(Reparacion r, String dx, {String detalles = ''}) {
    r.tecnico.registrarDiagnostico(r, dx);
    if (detalles.isNotEmpty) r.detalles = detalles;
    _guardarRep(r);
    notifyListeners();
  }

  String? recomendarServicio(Reparacion r, Servicio s) {
    if (r.serviciosAplicados.any((x) => x.servicio == s)) {
      return 'Ese servicio ya está en la reparación';
    }
    final sa = ServicioAplicado(servicio: s, recomendado: true);
    r.serviciosAplicados.add(sa);
    r.costoTotal += s.precioBase;
    _guardarRep(r);
    _p(_db.servicioAplicado(r.folio, sa));
    notifyListeners();
    return null;
  }

  String? solicitarAprobacion(Reparacion r) {
    if (r.estatusActual != Etapa.enDiagnostico) {
      return 'La cotización solo se envía en la etapa de diagnóstico';
    }
    if (r.costoTotal <= 0) return 'Define primero el costo de la reparación';
    r.cotizacionPendiente = true;
    _guardarRep(r);
    _notif(Notificacion(
        mensaje: 'Cotización lista para aprobar',
        detalle: '${r.folio} · ${r.titulo}',
        tipo: 'info',
        reparacion: r,
        cliente: r.cliente));
    notifyListeners();
    return null;
  }

  void aprobarCotizacion(Reparacion r) {
    r.cotizacionPendiente = false;
    r.cotizacionAprobada = true;
    cambiarEstatus(r, Etapa.enReparacion, comentario: 'Cotización aprobada por el cliente');
    _avisarStaff(r, 'Cotización aprobada', 'ok');
  }

  void rechazarCotizacion(Reparacion r) {
    r.cotizacionPendiente = false;
    r.cotizacionAprobada = false;
    _guardarRep(r);
    _avisarStaff(r, 'Cotización rechazada', 'alerta');
  }

  void _avisarStaff(Reparacion r, String msg, String tipo) {
    final d = '${r.folio} · ${r.cliente.nombre}';
    _notif(Notificacion(
        mensaje: msg, detalle: d, tipo: tipo, reparacion: r, tecnico: r.tecnico));
    _notif(Notificacion(
        mensaje: msg, detalle: d, tipo: tipo, reparacion: r, rol: Rol.admin));
    notifyListeners();
  }

  void registrarEntrega(Reparacion r) {
    if (!r.puedePasarA(Etapa.entregado)) return;
    r.cobradoEntrega = r.calcularSaldo();
    r.fechaEntrega = ahoraMx();
    r.anticipo = r.costoTotal; // se cobra el saldo completo
    cambiarEstatus(r, Etapa.entregado, comentario: 'Equipo entregado y cobrado');
  }

  void desactivarReparacion(Reparacion r) {
    r.activa = false;
    _guardarRep(r);
    notifyListeners();
  }

  // =====================================================================
  // CITAS
  // =====================================================================
  static const horaApertura = 9, horaCierre = 18; // último inicio: 17:00

  List<int> horasLibres(DateTime dia, {Cita? ignorar}) {
    if (dia.weekday == DateTime.sunday) return [];
    final ahora = ahoraMx();
    return [
      for (var h = horaApertura; h < horaCierre; h++)
        if (DateTime(dia.year, dia.month, dia.day, h).isAfter(ahora) &&
            !citas.any((c) =>
                c != ignorar &&
                c.estado == EstadoCita.agendada &&
                mismoDia(c.fechaHora, dia) &&
                c.fechaHora.hour == h))
          h
    ];
  }

  String? validarCita(DateTime dt, {Cita? ignorar}) {
    if (!dt.isAfter(ahoraMx())) return 'Elige una fecha y hora futuras';
    if (dt.weekday == DateTime.sunday) return 'El taller no abre los domingos';
    if (dt.hour < horaApertura || dt.hour >= horaCierre) {
      return 'Horario de atención: 9:00 a 18:00';
    }
    if (!horasLibres(dt, ignorar: ignorar).contains(dt.hour)) {
      return 'Ese horario ya está ocupado';
    }
    return null;
  }

  String? agendarCita(Equipo e, DateTime dt) {
    final err = validarCita(dt);
    if (err != null) return err;
    final c = Cita(idCita: ++_idCita, fechaHora: dt, equipo: e)..agendar();
    e.citas.add(c);
    citas.add(c);
    _p(_db.cita(c));
    _notif(Notificacion(
        mensaje: 'Nueva cita agendada',
        detalle: '${e.marca} ${e.modelo} · ${fecha(dt)} ${horaTxt(dt)}',
        tipo: 'info',
        rol: Rol.admin));
    notifyListeners();
    return null;
  }

  String? _reglaCambioCita(Cita c) {
    if (c.estado != EstadoCita.agendada) return 'Solo se pueden modificar citas agendadas';
    if (!rol.esAdmin && c.fechaHora.difference(ahoraMx()).inHours < 2) {
      return 'Solo se puede cancelar o reprogramar con 2 horas de anticipación';
    }
    return null;
  }

  String? cancelarCita(Cita c) {
    final e = _reglaCambioCita(c);
    if (e != null) return e;
    c.cancelar();
    _p(_db.cita(c));
    notifyListeners();
    return null;
  }

  String? reprogramarCita(Cita c, DateTime nueva) {
    final e = _reglaCambioCita(c) ?? validarCita(nueva, ignorar: c);
    if (e != null) return e;
    c.reprogramar(nueva);
    _p(_db.cita(c));
    notifyListeners();
    return null;
  }

  // =====================================================================
  // COTIZADOR
  // =====================================================================
  List<String> get categoriasFalla =>
      (servicios.where((s) => s.activo).map((s) => s.categoria).toSet().toList()..sort());

  Cotizacion? estimar({
    required String tipo,
    required String categoria,
    required String descripcion,
    required Cliente cliente,
  }) {
    final c = servicios.where((s) => s.activo && s.categoria == categoria).toList()
      ..sort((a, b) => a.precioBase.compareTo(b.precioBase));
    if (c.isEmpty) return null;
    return Cotizacion(
      idCotizacion: ++_idCot,
      tipoEquipo: tipo,
      categoriaFalla: categoria,
      descripcion: descripcion,
      servicio: c.first,
      cliente: cliente,
    )..calcularEstimado();
  }

  void solicitarCotizacion(Cotizacion q) {
    if (cotizaciones.contains(q)) return;
    q.solicitar();
    cotizaciones.add(q);
    _p(_db.cotizacion(q));
    _notif(Notificacion(
        mensaje: 'Cotización solicitada',
        detalle: '${q.cliente.nombre} · ${q.tipoEquipo} · ${q.categoriaFalla}',
        tipo: 'info',
        rol: Rol.admin));
    notifyListeners();
  }

  void marcarCotizacionAtendida(Cotizacion q) {
    q.estado = EstadoCotizacion.atendida;
    _p(_db.cotizacion(q));
    notifyListeners();
  }

  // =====================================================================
  // SERVICIOS (se desactivan, no se borran)
  // =====================================================================
  String? guardarServicio({
    Servicio? s,
    required String nombre,
    required String categoria,
    required double precio,
    required int dias,
  }) {
    final dup = servicios
        .any((x) => x != s && x.nombre.toLowerCase() == nombre.trim().toLowerCase());
    if (dup) return 'Ya existe un servicio con ese nombre';
    var srv = s;
    if (srv == null) {
      srv = Servicio(
          idServicio: ++_idSrv,
          nombre: nombre.trim(),
          categoria: categoria.trim(),
          precioBase: precio,
          tiempoDias: dias);
      servicios.add(srv);
    } else {
      srv.nombre = nombre.trim();
      srv.categoria = categoria.trim();
      srv.precioBase = precio;
      srv.tiempoDias = dias;
    }
    _p(_db.servicio(srv));
    notifyListeners();
    return null;
  }

  void alternarServicio(Servicio s) {
    s.activo = !s.activo;
    _p(_db.servicio(s));
    notifyListeners();
  }

  // =====================================================================
  // TÉCNICOS (con credenciales)
  // =====================================================================
  String? crearTecnico({
    required String nombre,
    required String especialidad,
    required String correo,
    required String usuarioNombre,
    required String contrasena,
  }) {
    final e = _duplicado(correo, usuarioNombre);
    if (e != null) return e;
    final t = Tecnico(
        idTecnico: ++_idTec, nombre: nombre.trim(), especialidad: especialidad.trim());
    final u = Usuario(
        nombre: t.nombre,
        correo: correo.trim(),
        nombreUsuario: usuarioNombre.trim(),
        contrasena: contrasena,
        rol: Rol.tecnico,
        tecnico: t);
    tecnicos.add(t);
    usuarios.add(u);
    _p(_db.tecnico(t));
    _p(_db.usuario(u));
    notifyListeners();
    return null;
  }

  void editarTecnico(Tecnico t, String nombre, String especialidad) {
    t.nombre = nombre.trim();
    t.especialidad = especialidad.trim();
    _p(_db.tecnico(t));
    for (final u in usuarios) {
      if (u.tecnico == t) {
        u.nombre = t.nombre;
        _p(_db.usuario(u));
      }
    }
    notifyListeners();
  }

  void alternarTecnico(Tecnico t) {
    t.activo = !t.activo;
    _p(_db.tecnico(t));
    notifyListeners();
  }

  // =====================================================================
  // NOTIFICACIONES Y REPUESTOS
  // =====================================================================
  void marcarLeida(Notificacion n) {
    n.marcarLeida();
    _p(_db.notificacion(n));
    notifyListeners();
  }

  void marcarTodasLeidas() {
    for (final n in notificacionesVisibles) {
      n.marcarLeida();
      _p(_db.notificacion(n));
    }
    notifyListeners();
  }

  void agregarRepuesto(String nombre, int stock) {
    final n = nombre.trim();
    final ex = repuestos.where((r) => r.nombre.toLowerCase() == n.toLowerCase());
    if (ex.isNotEmpty) {
      ex.first.stock += stock; // ya existe: se suma al inventario
      _p(_db.repuesto(ex.first));
    } else {
      final r = Repuesto(nombre: n, stock: stock);
      repuestos.add(r);
      _p(_db.repuesto(r));
    }
    notifyListeners();
  }
}