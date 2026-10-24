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
  final _folio = TextEditingController(text: 'TL-0245');
  Reparacion? _res;

  @override
  void initState() {
    super.initState();
    _res = app.buscarFolio(_folio.text);
  }

  void _consultar() {
    final r = app.buscarFolio(_folio.text);
    setState(() => _res = r);
    if (r == null) aviso(context, 'No se encontró ese folio');
  }

  @override
  Widget build(BuildContext context) {
    return Pantalla(
      cabecera: Column(children: const [
        Logo(tam: 150),
        SizedBox(height: 16),
        Text('Consulta tu reparación',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        SizedBox(height: 18),
      ]),
      hijos: [
        Campo('Folio de tu orden', _folio),
        Boton('Consultar', _consultar),
        const SizedBox(height: 6),
        if (_res != null)
          FilaReparacion(
            _res!,
            largo: true,
            mostrarCliente: false,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => SeguimientoScreen(_res!))),
          ),
      ],
    );
  }
}