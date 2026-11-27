import 'package:flutter/material.dart';
import '../core/mensajes.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/cliente.dart';
import '../models/equipo.dart';
import '../models/reparacion.dart';
import '../models/rol.dart';
import '../models/servicio.dart';
import '../models/tecnico.dart';

class AltaReparacionScreen extends StatefulWidget {
  /// Si se manda un equipo, se usa ese (y su cliente); si no, se captura todo aquí.
  final Equipo? equipo;
  const AltaReparacionScreen({super.key, this.equipo});
  @override
  State<AltaReparacionScreen> createState() => _AltaReparacionScreenState();
}

class _AltaReparacionScreenState extends State<AltaReparacionScreen> {
  static const _tipos = ['Celular', 'Laptop', 'PC', 'Tablet'];
  final _nombre = TextEditingController();
  final _tel = TextEditingController();
  final _marca = TextEditingController();
  final _imei = TextEditingController();
  final _falla = TextEditingController();
  final _acc = TextEditingController();
  final _precio = TextEditingController();
  final _anticipo = TextEditingController();
  final _detalles = TextEditingController();
  int _tipo = 0;
  Tecnico? _tec;
  Cliente? _conocido;
  final _sel = <Servicio>{};
  late DateTime _entrega = soloDia(ahoraMx()).add(const Duration(days: 3));
  String? _eNom, _eTel, _eMarca, _eImei, _eFalla, _ePrecio, _eAnt, _eFecha;

  @override
  void initState() {
    super.initState();
    final act = app.tecnicosActivos;
    _tec = act.isEmpty ? null : act.first;
  }

  double get _suma => _sel.fold(0.0, (s, x) => s + x.precioBase);

  double? _num(String s) =>
      double.tryParse(s.trim().replaceAll(RegExp(r'[\$,\s]'), ''));

  /// Si el celular ya existe, se reutiliza ese cliente.
  void _buscarCliente(String v) {
    final c = v.replaceAll(RegExp(r'\D'), '').length == 10 ? app.clientePorTelefono(v) : null;
    setState(() {
      _conocido = c;
      if (c != null) _nombre.text = c.nombre;
    });
  }

  void _guardar() {
    final fijo = widget.equipo;
    final tel = _tel.text.replaceAll(RegExp(r'\D'), '');
    final imei = _imei.text.trim();
    final precio = _precio.text.trim().isEmpty ? (_suma > 0 ? _suma : null) : _num(_precio.text);
    final ant = _anticipo.text.trim().isEmpty ? 0.0 : _num(_anticipo.text);

    setState(() {
      if (fijo == null) {
        _eNom = _nombre.text.trim().length < 3 ? 'Escribe el nombre del cliente' : null;
        _eTel = tel.length != 10 ? 'El celular debe tener 10 dígitos' : null;
        _eMarca = _marca.text.trim().isEmpty ? 'Escribe marca y modelo' : null;
        _eImei = imei.isNotEmpty && !RegExp(r'^[A-Za-z0-9]{5,20}$').hasMatch(imei)
            ? 'Solo letras y números, de 5 a 20 caracteres'
            : null;
        _eFalla = _falla.text.trim().length < 5 ? 'Describe la falla (mín. 5 caracteres)' : null;
      }
      _eFecha = _entrega.isBefore(soloDia(ahoraMx()))
          ? 'La fecha no puede ser anterior a hoy'
          : null;
      _ePrecio = (precio == null || precio <= 0) ? 'Escribe el precio de la reparación' : null;
      _eAnt = (ant == null || ant < 0)
          ? 'Anticipo no válido'
          : (precio != null && ant > precio)
              ? 'El anticipo no puede ser mayor al precio'
              : null;
    });
    if ([_eNom, _eTel, _eMarca, _eImei, _eFalla, _eFecha, _ePrecio, _eAnt]
        .any((e) => e != null)) {
      return;
    }

    final tec = app.rol == Rol.tecnico ? app.usuario?.tecnico : _tec;
    final Reparacion r;
    if (fijo != null) {
      r = app.altaReparacion(
        equipo: fijo,
        servicios: _sel.toList(),
        fechaEstimada: _entrega,
        tecnico: tec ?? app.tecnicoPorDefecto(),
        precio: precio!,
        anticipo: ant!,
        detalles: _detalles.text.trim(),
      );
    } else {
      r = app.altaRapida(
        nombre: _nombre.text,
        telefono: tel,
        tipo: _tipos[_tipo],
        marcaModelo: _marca.text,
        imei: imei,
        falla: _falla.text.trim(),
        accesorios: _acc.text.trim(),
        servicios: _sel.toList(),
        fechaEstimada: _entrega,
        tecnico: tec,
        precio: precio!,
        anticipo: ant!,
        detalles: _detalles.text.trim(),
      );
    }
    aviso(context, 'Orden ${r.folio} generada');
    _avisoFinal(r);
  }

  Future<void> _avisoFinal(Reparacion r) async {
    await avisarCliente(context, r);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final fijo = widget.equipo;
    final hoy = soloDia(ahoraMx());
    final servicios = app.servicios.where((s) => s.activo).toList();
    return Pantalla(
      sup: 'Recepción',
      titulo: 'Alta de reparación',
      hijos: [
        if (fijo != null)
          Tarjeta(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(fijo.cliente.nombre,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              Text(fijo.cliente.telefono.isEmpty ? 'Sin celular' : fijo.cliente.telefono,
                  style: const TextStyle(color: C.tenue)),
              const SizedBox(height: 6),
              Text('${fijo.marca} ${fijo.modelo} · ${fijo.descripcionFalla}',
                  style: const TextStyle(color: C.tenue)),
            ]),
          )
        else ...[
          Campo('Celular del cliente', _tel,
              hint: '10 dígitos',
              tipo: TextInputType.phone,
              error: _eTel,
              onChanged: _buscarCliente),
          Campo('Nombre del cliente', _nombre, hint: 'Ana Pérez', error: _eNom),
          if (_conocido != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text('Cliente existente: se agregará el equipo a ${_conocido!.nombre}.',
                  style: const TextStyle(color: C.navSel, fontSize: 12)),
            ),
          const Text('Tipo de equipo',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _tipos.length; i++)
              Pildora(_tipos[i], _tipo == i, () => setState(() => _tipo = i)),
          ]),
          const SizedBox(height: 16),
          Campo('Marca y modelo', _marca, hint: 'Apple iPhone 12', error: _eMarca),
          Campo('IMEI / Número de serie (opcional)', _imei, error: _eImei),
          Campo('Falla reportada', _falla,
              hint: 'Pantalla rota, no responde al tacto', lineas: 2, error: _eFalla),
          Campo('Accesorios entregados (opcional)', _acc, hint: 'Cargador, funda'),
        ],
        if (servicios.isNotEmpty) ...[
          const Text('Servicios (opcional)',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in servicios)
              Pildora(s.nombre, _sel.contains(s), () => setState(() {
                    if (!_sel.remove(s)) _sel.add(s);
                  })),
          ]),
          if (_sel.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Suma de servicios: ${money(_suma)}',
                  style: const TextStyle(color: C.tenue)),
            ),
          const SizedBox(height: 16),
        ],
        if (app.rol != Rol.tecnico && app.tecnicosActivos.isNotEmpty)
          Desplegable<Tecnico>(
            'Técnico asignado',
            _tec,
            [
              for (final t in app.tecnicosActivos)
                DropdownMenuItem(value: t, child: Text(t.nombre)),
            ],
            (v) => setState(() => _tec = v),
          ),
        CampoFecha('Fecha estimada de entrega', _entrega, (d) => setState(() => _entrega = d),
            primera: hoy, ultima: hoy.add(const Duration(days: 365)), error: _eFecha),
        Campo('Precio de la reparación (\$)', _precio,
            hint: _suma > 0 ? _suma.round().toString() : '1800',
            tipo: const TextInputType.numberWithOptions(decimal: true),
            error: _ePrecio),
        Campo('Anticipo (\$) · opcional', _anticipo,
            hint: '500',
            tipo: const TextInputType.numberWithOptions(decimal: true),
            error: _eAnt),
        Campo('Detalles (opcional)', _detalles, hint: 'Observaciones de recepción', lineas: 2),
      ],
      abajo: Boton('Guardar y generar orden', _guardar),
    );
  }
}