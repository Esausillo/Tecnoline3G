import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';

class RepuestosScreen extends StatefulWidget {
  const RepuestosScreen({super.key});
  @override
  State<RepuestosScreen> createState() => _RepuestosScreenState();
}

class _RepuestosScreenState extends State<RepuestosScreen> {
  String _q = '';

    Future<void> _agregar() async {
    final v = await dialogoCampos(context, 'Agregar repuesto', ['Nombre', 'Stock']);
    if (v == null) return;
    final stock = int.tryParse(v[1]);
    if (v[0].length < 3) return aviso(context, 'Escribe el nombre del repuesto');
    if (stock == null || stock < 0) return aviso(context, 'El stock debe ser un número válido');
    app.agregarRepuesto(v[0], stock);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final lista = app.repuestos
            .where((r) => r.nombre.toLowerCase().contains(_q.toLowerCase()))
            .toList();
        return Pantalla(
          sup: 'Inventario',
          titulo: 'Repuestos',
          hijos: [
            Buscador('Buscar repuesto', (v) => setState(() => _q = v)),
            for (final r in lista)
              Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.nombre,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('Stock: ${r.stock}', style: const TextStyle(color: C.tenue)),
                    ]),
                  ),
                  ChipEstado(r.estado),
                ]),
              ),
          ],
          abajo: Boton('+ Agregar repuesto', _agregar),
        );
      },
    );
  }
}