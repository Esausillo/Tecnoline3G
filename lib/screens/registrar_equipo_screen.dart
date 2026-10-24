import 'package:flutter/material.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';

class RegistrarEquipoScreen extends StatefulWidget {
  const RegistrarEquipoScreen({super.key});
  @override
  State<RegistrarEquipoScreen> createState() => _RegistrarEquipoScreenState();
}

class _RegistrarEquipoScreenState extends State<RegistrarEquipoScreen> {
  static const _tipos = ['Celular', 'Laptop', 'PC', 'Tablet'];
  final _cliente = TextEditingController();
  final _marca = TextEditingController();
  final _imei = TextEditingController();
  final _falla = TextEditingController();
  final _acc = TextEditingController();
  int _tipo = 0;
  String? _eCli, _eMarca, _eImei, _eFalla;

  void _guardar() {
    final imei = _imei.text.trim();
    setState(() {
      _eCli = _cliente.text.trim().length < 3
          ? 'Escribe el nombre del cliente (mín. 3 letras)'
          : null;
      _eMarca = _marca.text.trim().isEmpty ? 'Escribe marca y modelo' : null;
      _eImei = imei.isNotEmpty && !RegExp(r'^[A-Za-z0-9]{5,20}$').hasMatch(imei)
          ? 'Solo letras y números, de 5 a 20 caracteres'
          : null;
      _eFalla = _falla.text.trim().length < 5
          ? 'Describe la falla (mín. 5 caracteres)'
          : null;
    });
    if ([_eCli, _eMarca, _eImei, _eFalla].any((e) => e != null)) return;

    final r = app.registrarEquipo(
      cliente: _cliente.text.trim(),
      tipo: _tipos[_tipo],
      marcaModelo: _marca.text,
      imei: imei,
      falla: _falla.text.trim(),
      accesorios: _acc.text.trim(),
    );
    aviso(context, 'Orden ${r.folio} generada');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Pantalla(
      sup: 'Nueva orden',
      titulo: 'Registrar equipo',
      hijos: [
        Campo('Cliente', _cliente, hint: 'Ana Pérez', error: _eCli),
        const Text('Tipo de equipo',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < _tipos.length; i++)
            Pildora(_tipos[i], _tipo == i, () => setState(() => _tipo = i)),
        ]),
        const SizedBox(height: 16),
        Campo('Marca y modelo', _marca, hint: 'Apple iPhone 12', error: _eMarca),
        Campo('IMEI / Número de serie', _imei, hint: 'IMEI', error: _eImei),
        Campo('Falla reportada', _falla,
            hint: 'Pantalla rota, no responde al tacto', error: _eFalla),
        Campo('Accesorios entregados', _acc, hint: 'Cargador, funda'),
        CajaPunteada(
          onTap: () => aviso(context, 'Aquí se conectará la cámara / galería'),
          child: const Center(
              child: Text('Agregar fotos del estado del equipo',
                  style: TextStyle(color: Color(0xFF9A93B8)))),
        ),
      ],
      abajo: Boton('Guardar y generar orden', _guardar),
    );
  }
}