import 'package:flutter/material.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/reparacion.dart';
import 'seguimiento_screen.dart';

class ConsultaFolioScreen extends StatefulWidget {
  const ConsultaFolioScreen({super.key});
  @override
  State<ConsultaFolioScreen> createState() => _ConsultaFolioScreenState();
}

class _ConsultaFolioScreenState extends State<ConsultaFolioScreen> {
  final _folio = TextEditingController();
  Reparacion? _res;
  bool _buscado = false;
  String? _error;

  void _consultar() {
    final f = _folio.text.trim();
    if (f.isEmpty) {
      setState(() {
        _error = 'Escribe tu folio';
        _res = null;
        _buscado = false;
      });
      return;
    }
    setState(() {
      _error = null;
      _res = app.buscarFolio(f);
      _buscado = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Pantalla(
      cabecera: const Column(children: [
        Logo(tam: 150),
        SizedBox(height: 16),
        Text('Consulta tu reparación',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        SizedBox(height: 18),
      ]),
      hijos: [
        Campo('Folio de tu orden', _folio, hint: 'TL-0001', error: _error),
        Boton('Consultar', _consultar),
        const SizedBox(height: 6),
        if (_res != null)
          FilaReparacion(
            _res!,
            largo: true,
            mostrarCliente: false,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => SeguimientoScreen(_res!))),
          )
        else if (_buscado)
          const Vacio('No se encontró ese folio', icono: Icons.search_off),
      ],
    );
  }
}