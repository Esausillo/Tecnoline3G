import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import 'cliente_detalle_screen.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});
  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  String _q = '';

  Future<void> _nuevo() async {
    final v = await dialogoCampos(context, 'Nuevo cliente', ['Nombre', 'Teléfono (10 dígitos)']);
    if (!mounted || v == null) return;
    if (v[0].length < 3) {
      aviso(context, 'El nombre debe tener al menos 3 letras');
      return;
    }
    if (!RegExp(r'^\d{10}$').hasMatch(v[1].replaceAll(' ', ''))) {
      aviso(context, 'El teléfono debe tener 10 dígitos');
      return;
    }
    app.agregarCliente(v[0], v[1]);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final lista = app.clientes
                        .where((c) => c.activo && c.nombre.toLowerCase().contains(_q.toLowerCase()))
            .toList();
        return Pantalla(
          sup: 'Directorio',
          titulo: 'Clientes',
          hijos: [
            Buscador('Buscar cliente', (v) => setState(() => _q = v)),
            if (lista.isEmpty)
              const Tarjeta(
                child: Center(
                  child: Text('No hay clientes que mostrar',
                      style: TextStyle(color: C.tenue)),
                ),
              ),
            for (final c in lista)
              Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => ClienteDetalleScreen(c))),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(c.nombre,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(c.telefono.isEmpty ? '—' : c.telefono,
                          style: const TextStyle(color: C.tenue)),
                    ]),
                  ),
                  ChipEstado('${c.equipos.length} equipo${c.equipos.length == 1 ? '' : 's'}'),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Eliminar cliente',
                    icon: const Icon(Icons.delete_outline, color: C.rojo),
                    onPressed: () => borrarCliente(context, c),
                  ),
                ]),
              ),
          ],
          abajo: Boton('+ Nuevo cliente', _nuevo),
        );
      },
    );
  }
}