import 'package:sqflite/sqflite.dart';
import '../models/cita.dart';
import '../models/cliente.dart';
import '../models/cotizacion.dart';
import '../models/equipo.dart';
import '../models/etapa.dart';
import '../models/historial_estado.dart';
import '../models/notificacion.dart';
import '../models/reparacion.dart';
import '../models/repuesto.dart';
import '../models/rol.dart';
import '../models/servicio.dart';
import '../models/servicio_aplicado.dart';
import '../models/tecnico.dart';
import '../models/usuario.dart';

class Datos {
  final clientes = <Cliente>[];
  final equipos = <Equipo>[];
  final tecnicos = <Tecnico>[];
  final usuarios = <Usuario>[];
  final servicios = <Servicio>[];
  final citas = <Cita>[];
  final cotizaciones = <Cotizacion>[];
  final reparaciones = <Reparacion>[];
  final notificaciones = <Notificacion>[];
  final repuestos = <Repuesto>[];
}

const _esquema = [
  'CREATE TABLE clientes (id INTEGER PRIMARY KEY, nombre TEXT NOT NULL, telefono TEXT, correo TEXT, usuario TEXT, sal TEXT, hash TEXT, activo INTEGER, notificar INTEGER)',
  'CREATE TABLE tecnicos (id INTEGER PRIMARY KEY, nombre TEXT NOT NULL, especialidad TEXT, activo INTEGER)',
  'CREATE TABLE usuarios (correo TEXT PRIMARY KEY, nombre TEXT NOT NULL, usuario TEXT, sal TEXT, hash TEXT, rol TEXT, tecnico_id INTEGER, activo INTEGER)',
  'CREATE TABLE servicios (id INTEGER PRIMARY KEY, nombre TEXT NOT NULL, categoria TEXT, precio REAL, dias INTEGER, activo INTEGER)',
  'CREATE TABLE equipos (id INTEGER PRIMARY KEY, cliente_id INTEGER NOT NULL, tipo TEXT, marca TEXT, modelo TEXT, falla TEXT, imei TEXT, accesorios TEXT)',
  'CREATE TABLE citas (id INTEGER PRIMARY KEY, equipo_id INTEGER NOT NULL, fecha TEXT, estado INTEGER)',
  'CREATE TABLE cotizaciones (id INTEGER PRIMARY KEY, cliente_id INTEGER NOT NULL, servicio_id INTEGER NOT NULL, tipo TEXT, categoria TEXT, descripcion TEXT, costo_min REAL, costo_max REAL, tiempo TEXT, fecha TEXT, estado INTEGER)',
  'CREATE TABLE reparaciones (folio TEXT PRIMARY KEY, equipo_id INTEGER NOT NULL, tecnico_id INTEGER NOT NULL, ingreso TEXT, entrega_est TEXT, costo REAL, anticipo REAL, detalles TEXT, asunto TEXT, repuesto TEXT, nota TEXT, diagnostico TEXT, cot_pend INTEGER, cot_aprob INTEGER, activa INTEGER, estatus INTEGER, cobrado_entrega REAL, fecha_entrega TEXT)',
  'CREATE TABLE servicios_aplicados (folio TEXT, servicio_id INTEGER, precio REAL, detalle TEXT, recomendado INTEGER, PRIMARY KEY (folio, servicio_id))',
  'CREATE TABLE historial (folio TEXT, id INTEGER, etapa INTEGER, fecha TEXT, comentario TEXT, PRIMARY KEY (folio, id))',
  'CREATE TABLE notificaciones (id INTEGER PRIMARY KEY, mensaje TEXT, detalle TEXT, tipo TEXT, fecha TEXT, leida INTEGER, folio TEXT, cliente_id INTEGER, tecnico_id INTEGER, rol TEXT)',
  'CREATE TABLE repuestos (nombre TEXT PRIMARY KEY, stock INTEGER, minimo INTEGER)',
];

int _b(bool v) => v ? 1 : 0;
String _s(Object? v) => (v as String?) ?? '';
double _n(Object? v) => ((v as num?) ?? 0).toDouble();

class Db {
  late final Future<Database> _fut = _abrir();

  Future<Database> _abrir() async {
    final ruta = '${await getDatabasesPath()}/tecnoline3g.db';
    return openDatabase(
      ruta,
      version: 1,
      onCreate: (d, v) async {
        final b = d.batch();
        for (final s in _esquema) {
          b.execute(s);
        }
        await b.commit(noResult: true);
      },
    );
  }

  Future<void> _put(String tabla, Map<String, Object?> fila) async {
    final d = await _fut;
    await d.insert(tabla, fila, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ----------------------------- ESCRITURA -----------------------------
  Future<void> cliente(Cliente c) => _put('clientes', {
        'id': c.idCliente,
        'nombre': c.nombre,
        'telefono': c.telefono,
        'correo': c.correo,
        'usuario': c.usuario,
        'sal': c.sal,
        'hash': c.hash,
        'activo': _b(c.activo),
        'notificar': _b(c.notificar),
      });

  Future<void> tecnico(Tecnico t) => _put('tecnicos', {
        'id': t.idTecnico,
        'nombre': t.nombre,
        'especialidad': t.especialidad,
        'activo': _b(t.activo),
      });

  Future<void> usuario(Usuario u) => _put('usuarios', {
        'correo': u.correo,
        'nombre': u.nombre,
        'usuario': u.nombreUsuario,
        'sal': u.sal,
        'hash': u.hash,
        'rol': u.rol.name,
        'tecnico_id': u.tecnico?.idTecnico,
        'activo': _b(u.activo),
      });

  Future<void> servicio(Servicio s) => _put('servicios', {
        'id': s.idServicio,
        'nombre': s.nombre,
        'categoria': s.categoria,
        'precio': s.precioBase,
        'dias': s.tiempoDias,
        'activo': _b(s.activo),
      });

  Future<void> equipo(Equipo e) => _put('equipos', {
        'id': e.idEquipo,
        'cliente_id': e.cliente.idCliente,
        'tipo': e.tipo,
        'marca': e.marca,
        'modelo': e.modelo,
        'falla': e.descripcionFalla,
        'imei': e.imei,
        'accesorios': e.accesorios,
      });

  Future<void> cita(Cita c) => _put('citas', {
        'id': c.idCita,
        'equipo_id': c.equipo.idEquipo,
        'fecha': c.fechaHora.toIso8601String(),
        'estado': c.estado.index,
      });

  Future<void> cotizacion(Cotizacion q) => _put('cotizaciones', {
        'id': q.idCotizacion,
        'cliente_id': q.cliente.idCliente,
        'servicio_id': q.servicio.idServicio,
        'tipo': q.tipoEquipo,
        'categoria': q.categoriaFalla,
        'descripcion': q.descripcion,
        'costo_min': q.costoMin,
        'costo_max': q.costoMax,
        'tiempo': q.tiempoEstimado,
        'fecha': q.fecha.toIso8601String(),
        'estado': q.estado.index,
      });

  Future<void> reparacion(Reparacion r) => _put('reparaciones', {
        'folio': r.folio,
        'equipo_id': r.equipo.idEquipo,
        'tecnico_id': r.tecnico.idTecnico,
        'ingreso': r.fechaIngreso.toIso8601String(),
        'entrega_est': r.fechaEstimadaEntrega.toIso8601String(),
        'costo': r.costoTotal,
        'anticipo': r.anticipo,
        'detalles': r.detalles,
        'asunto': r.asunto,
        'repuesto': r.repuesto,
        'nota': r.notaTecnico,
        'diagnostico': r.diagnostico,
        'cot_pend': _b(r.cotizacionPendiente),
        'cot_aprob': _b(r.cotizacionAprobada),
        'activa': _b(r.activa),
        'estatus': r.estatusActual.index,
        'cobrado_entrega': r.cobradoEntrega,
        'fecha_entrega': r.fechaEntrega?.toIso8601String(),
      });

  Future<void> servicioAplicado(String folio, ServicioAplicado s) =>
      _put('servicios_aplicados', {
        'folio': folio,
        'servicio_id': s.servicio.idServicio,
        'precio': s.precioAplicado,
        'detalle': s.detalle,
        'recomendado': _b(s.recomendado),
      });

  Future<void> historial(String folio, HistorialEstado h) => _put('historial', {
        'folio': folio,
        'id': h.idHistorial,
        'etapa': h.etapa.index,
        'fecha': h.fechaHora.toIso8601String(),
        'comentario': h.comentario,
      });

  Future<void> notificacion(Notificacion n) => _put('notificaciones', {
        'id': n.idNotificacion,
        'mensaje': n.mensaje,
        'detalle': n.detalle,
        'tipo': n.tipo,
        'fecha': n.fechaEnvio.toIso8601String(),
        'leida': _b(n.leida),
        'folio': n.reparacion?.folio,
        'cliente_id': n.cliente?.idCliente,
        'tecnico_id': n.tecnico?.idTecnico,
        'rol': n.rol?.name,
      });

  Future<void> repuesto(Repuesto r) => _put('repuestos', {
        'nombre': r.nombre,
        'stock': r.stock,
        'minimo': r.minimo,
      });

  Future<void> borrarCliente(int id) async {
    final d = await _fut;
    await d.delete('equipos', where: 'cliente_id = ?', whereArgs: [id]);
    await d.delete('clientes', where: 'id = ?', whereArgs: [id]);
  }

  // ------------------------------ LECTURA ------------------------------
  Future<Datos> cargar() async {
    final d = await _fut;
    final s = Datos();
    final cli = <int, Cliente>{};
    final tec = <int, Tecnico>{};
    final srv = <int, Servicio>{};
    final eq = <int, Equipo>{};
    final rep = <String, Reparacion>{};

    for (final m in await d.query('clientes', orderBy: 'id')) {
      final c = Cliente(
        idCliente: m['id'] as int,
        nombre: _s(m['nombre']),
        telefono: _s(m['telefono']),
        correo: _s(m['correo']),
        usuario: _s(m['usuario']),
      )
        ..activo = m['activo'] == 1
        ..notificar = m['notificar'] == 1
        ..registrado = true;
      if (_s(m['hash']).isNotEmpty) {
        c.restaurarCredenciales(_s(m['sal']), _s(m['hash']));
      }
      cli[c.idCliente] = c;
      s.clientes.add(c);
    }

    for (final m in await d.query('tecnicos', orderBy: 'id')) {
      final t = Tecnico(
        idTecnico: m['id'] as int,
        nombre: _s(m['nombre']),
        especialidad: _s(m['especialidad']),
        activo: m['activo'] == 1,
      );
      tec[t.idTecnico] = t;
      s.tecnicos.add(t);
    }

    for (final m in await d.query('usuarios')) {
      final tid = m['tecnico_id'] as int?;
      s.usuarios.add(Usuario.restaurar(
        nombre: _s(m['nombre']),
        correo: _s(m['correo']),
        nombreUsuario: _s(m['usuario']),
        rol: Rol.values.byName(_s(m['rol'])),
        tecnico: tid == null ? null : tec[tid],
        sal: _s(m['sal']),
        hash: _s(m['hash']),
      )..activo = m['activo'] == 1);
    }

    for (final m in await d.query('servicios', orderBy: 'id')) {
      final sv = Servicio(
        idServicio: m['id'] as int,
        nombre: _s(m['nombre']),
        categoria: _s(m['categoria']),
        precioBase: _n(m['precio']),
        tiempoDias: (m['dias'] as int?) ?? 1,
        activo: m['activo'] == 1,
      );
      srv[sv.idServicio] = sv;
      s.servicios.add(sv);
    }

    for (final m in await d.query('equipos', orderBy: 'id')) {
      final c = cli[m['cliente_id'] as int];
      if (c == null) continue;
      final e = Equipo(
        idEquipo: m['id'] as int,
        tipo: _s(m['tipo']),
        marca: _s(m['marca']),
        modelo: _s(m['modelo']),
        descripcionFalla: _s(m['falla']),
        cliente: c,
        imei: _s(m['imei']),
        accesorios: _s(m['accesorios']),
      );
      c.equipos.add(e);
      eq[e.idEquipo] = e;
      s.equipos.add(e);
    }

    for (final m in await d.query('citas', orderBy: 'id')) {
      final e = eq[m['equipo_id'] as int];
      if (e == null) continue;
      final c = Cita(
        idCita: m['id'] as int,
        fechaHora: DateTime.parse(_s(m['fecha'])),
        equipo: e,
        estado: EstadoCita.values[m['estado'] as int],
      );
      e.citas.add(c);
      s.citas.add(c);
    }

    for (final m in await d.query('cotizaciones', orderBy: 'id')) {
      final c = cli[m['cliente_id'] as int];
      final sv = srv[m['servicio_id'] as int];
      if (c == null || sv == null) continue;
      s.cotizaciones.add(Cotizacion(
        idCotizacion: m['id'] as int,
        tipoEquipo: _s(m['tipo']),
        categoriaFalla: _s(m['categoria']),
        descripcion: _s(m['descripcion']),
        servicio: sv,
        cliente: c,
      )
        ..costoMin = _n(m['costo_min'])
        ..costoMax = _n(m['costo_max'])
        ..tiempoEstimado = _s(m['tiempo'])
        ..fecha = DateTime.parse(_s(m['fecha']))
        ..estado = EstadoCotizacion.values[m['estado'] as int]);
    }

    final hist = <String, List<HistorialEstado>>{};
    for (final m in await d.query('historial', orderBy: 'folio, id')) {
      (hist[_s(m['folio'])] ??= []).add(HistorialEstado(
        idHistorial: m['id'] as int,
        etapa: Etapa.values[m['etapa'] as int],
        fechaHora: DateTime.parse(_s(m['fecha'])),
        comentario: _s(m['comentario']),
      )..registrar());
    }

    for (final m in await d.query('reparaciones', orderBy: 'folio')) {
      final e = eq[m['equipo_id'] as int];
      final t = tec[m['tecnico_id'] as int];
      if (e == null || t == null) continue;
      final r = Reparacion(
        folio: _s(m['folio']),
        fechaIngreso: DateTime.parse(_s(m['ingreso'])),
        fechaEstimadaEntrega: DateTime.parse(_s(m['entrega_est'])),
        equipo: e,
        tecnico: t,
        costoTotal: _n(m['costo']),
        anticipo: _n(m['anticipo']),
        detalles: _s(m['detalles']),
        asunto: _s(m['asunto']),
        repuesto: _s(m['repuesto']),
        notaTecnico: _s(m['nota']),
      )
        ..diagnostico = _s(m['diagnostico'])
        ..cotizacionPendiente = m['cot_pend'] == 1
        ..cotizacionAprobada = m['cot_aprob'] == 1
        ..activa = m['activa'] == 1
        ..cobradoEntrega = _n(m['cobrado_entrega'])
        ..fechaEntrega = m['fecha_entrega'] == null
            ? null
            : DateTime.parse(_s(m['fecha_entrega']));
      r.restaurarHistorial(hist[r.folio] ?? [], Etapa.values[m['estatus'] as int]);
      rep[r.folio] = r;
      s.reparaciones.add(r);
    }

    for (final m in await d.query('servicios_aplicados')) {
      final r = rep[_s(m['folio'])];
      final sv = srv[m['servicio_id'] as int];
      if (r == null || sv == null) continue;
      r.serviciosAplicados.add(ServicioAplicado(
        servicio: sv,
        precio: _n(m['precio']),
        detalle: _s(m['detalle']),
        recomendado: m['recomendado'] == 1,
      ));
    }

    for (final m in await d.query('notificaciones', orderBy: 'id')) {
      final folio = m['folio'] as String?;
      final cid = m['cliente_id'] as int?;
      final tid = m['tecnico_id'] as int?;
      final rol = m['rol'] as String?;
      s.notificaciones.add(Notificacion(
        id: m['id'] as int,
        mensaje: _s(m['mensaje']),
        detalle: _s(m['detalle']),
        tipo: _s(m['tipo']),
        reparacion: folio == null ? null : rep[folio],
        cliente: cid == null ? null : cli[cid],
        tecnico: tid == null ? null : tec[tid],
        rol: rol == null ? null : Rol.values.byName(rol),
        fechaEnvio: DateTime.parse(_s(m['fecha'])),
        leida: m['leida'] == 1,
      ));
    }

    for (final m in await d.query('repuestos', orderBy: 'nombre')) {
      s.repuestos.add(Repuesto(
        nombre: _s(m['nombre']),
        stock: (m['stock'] as int?) ?? 0,
        minimo: (m['minimo'] as int?) ?? 3,
      ));
    }
    return s;
  }
}