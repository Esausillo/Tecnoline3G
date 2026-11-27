import 'package:flutter/material.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/cliente.dart';
import '../models/equipo.dart';
import '../models/rol.dart';

class EquipoFormScreen extends StatefulWidget {
  final Equipo? equipo; // null = registrar, con valor = editar
  const EquipoFormScreen({super.key, this.equipo});
  @override
  State<EquipoFormScreen> createState() => _EquipoFormScreenState();
}

class _EquipoFormScreenState extends State<EquipoFormScreen> {
  static const _tipos = ['Celular', 'Laptop', 'PC', 'Tablet'];
  late final _marca = TextEditingController(text: widget.equipo?.marca ?? '');
  late final _modelo = TextEditingController(text: widget.equipo?.modelo ?? '');
  late final _falla = TextEditingController(text: widget.equipo?.descripcionFalla ?? '');
  late final _imei = TextEditingController(text: widget.equipo?.imei ?? '');
  late final _acc = TextEditingController(text: widget.equipo?.accesorios ?? '');
  late int _tipo = widget.equipo == null
      ? 0
      : (_tipos.indexOf(widget.equipo!.tipo) < 0 ? 0 : _tipos.indexOf(widget.equipo!.tipo));
  Cliente? _cliente;
  String? _eCli, _eMarca, _eModelo, _eFalla, _eImei;

  bool get _editando => widget.equipo != null;
  bool get _eligeCliente => !_editando && app.rol != Rol.cliente;

  void _guardar() {
    final imei = _imei.text.trim();
    setState(() {
      _eCli = _eligeCliente && _cliente == null ? 'Elige el cliente' : null;
      _eMarca = _marca.text.trim().length < 2 ? 'Escribe la marca' : null;
      _eModelo = _modelo.text.trim().isEmpty ? 'Escribe el modelo' : null;
      _eFalla = _falla.text.trim().length < 5 ? 'Describe la falla (mín. 5 caracteres)' : null;
      _eImei = imei.isNotEmpty && !RegExp(r'^[A-Za-z0-9]{5,20}$').hasMatch(imei)
          ? 'Solo letras y números, de 5 a 20 caracteres'
          : null;
    });
    if ([_eCli, _eMarca, _eModelo, _eFalla, _eImei].any((e) => e != null)) return;

    if (_editando) {
      app.editarEquipo(widget.equipo!,
          tipo: _tipos[_tipo],
          marca: _marca.text,
          modelo: _modelo.text,
          descripcion: _falla.text,
          imei: imei,
          accesorios: _acc.text);
      aviso(context, 'Equipo actualizado');
      Navigator.pop(context, widget.equipo);
      return;
    }
    final dueno = app.rol == Rol.cliente ? app.usuario?.cliente : _cliente;
    if (dueno == null) {
      aviso(context, 'No se pudo identificar al cliente');
      return;
    }
    final e = app.agregarEquipo(
        cliente: dueno,
        tipo: _tipos[_tipo],
        marca: _marca.text,
        modelo: _modelo.text,
        descripcion: _falla.text,
        imei: imei,
        accesorios: _acc.text);
    aviso(context, 'Equipo registrado');
    Navigator.pop(context, e);
  }

  @override
  Widget build(BuildContext context) {
    final clientes = app.clientes.where((c) => c.activo).toList();
    return Pantalla(
      sup: _editando ? 'Editar' : 'Nuevo',
      titulo: _editando ? 'Editar equipo' : 'Registrar equipo',
      hijos: [
        if (_eligeCliente)
          Desplegable<Cliente>(
            'Cliente',
            _cliente,
            [for (final c in clientes) DropdownMenuItem(value: c, child: Text(c.nombre))],
            (v) => setState(() => _cliente = v),
            error: _eCli,
          ),
        const Text('Tipo de equipo',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < _tipos.length; i++)
            Pildora(_tipos[i], _tipo == i, () => setState(() => _tipo = i)),
        ]),
        const SizedBox(height: 16),
        Campo('Marca', _marca, hint: 'Apple', error: _eMarca),
        Campo('Modelo', _modelo, hint: 'iPhone 12', error: _eModelo),
        Campo('Descripción de la falla', _falla,
            hint: 'Pantalla rota, no responde al tacto', lineas: 2, error: _eFalla),
        Campo('IMEI / Número de serie (opcional)', _imei, error: _eImei),
        Campo('Accesorios entregados (opcional)', _acc, hint: 'Cargador, funda'),
      ],
      abajo: Boton(_editando ? 'Guardar cambios' : 'Registrar equipo', _guardar),
    );
  }
}