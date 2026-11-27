import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/servicio.dart';
import '../models/rol.dart';

class ServiciosScreen extends StatefulWidget {
  const ServiciosScreen({super.key});
  @override
  State<ServiciosScreen> createState() => _ServiciosScreenState();
}

class _ServiciosScreenState extends State<ServiciosScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final admin = app.rol.gestionarServicios;
        final lista = app.servicios
            .where((s) =>
                (admin || s.activo) &&
                '${s.nombre} ${s.categoria}'.toLowerCase().contains(_q.toLowerCase()))
            .toList();
        return Pantalla(
          sup: admin ? 'Administración' : 'Catálogo',
          titulo: 'Servicios',
          hijos: [
            Buscador('Buscar servicio', (v) => setState(() => _q = v)),
            if (lista.isEmpty)
              const Vacio('No hay servicios que mostrar', icono: Icons.build_outlined),
            for (final s in lista)
              Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                onTap: admin
                    ? () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => ServicioFormScreen(servicio: s)))
                    : null,
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.nombre,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('${s.categoria} · ${s.tiempoEstimado}',
                          style: const TextStyle(color: C.tenue)),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(money(s.precioBase),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    if (admin) ...[
                      const SizedBox(height: 4),
                      ChipEstado(s.activo ? 'Activo' : 'Inactivo'),
                    ],
                  ]),
                ]),
              ),
          ],
          abajo: admin
              ? Boton('+ Nuevo servicio', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ServicioFormScreen())))
              : null,
        );
      },
    );
  }
}

class ServicioFormScreen extends StatefulWidget {
  final Servicio? servicio;
  const ServicioFormScreen({super.key, this.servicio});
  @override
  State<ServicioFormScreen> createState() => _ServicioFormScreenState();
}

class _ServicioFormScreenState extends State<ServicioFormScreen> {
  late final _nombre = TextEditingController(text: widget.servicio?.nombre ?? '');
  late final _cat = TextEditingController(text: widget.servicio?.categoria ?? '');
  late final _precio = TextEditingController(
      text: widget.servicio == null ? '' : widget.servicio!.precioBase.round().toString());
  late final _dias = TextEditingController(text: widget.servicio?.tiempoDias.toString() ?? '');
  String? _eN, _eC, _eP, _eD;

  void _guardar() {
    final precio = double.tryParse(_precio.text.trim().replaceAll(RegExp(r'[\$,\s]'), ''));
    final dias = int.tryParse(_dias.text.trim());
    setState(() {
      _eN = _nombre.text.trim().length < 3 ? 'Escribe el nombre (mín. 3 letras)' : null;
      _eC = _cat.text.trim().length < 3 ? 'Escribe la categoría' : null;
      _eP = (precio == null || precio <= 0) ? 'Precio base no válido' : null;
      _eD = (dias == null || dias < 1) ? 'Tiempo en días (mínimo 1)' : null;
    });
    if ([_eN, _eC, _eP, _eD].any((e) => e != null)) return;
    final err = app.guardarServicio(
        s: widget.servicio,
        nombre: _nombre.text,
        categoria: _cat.text,
        precio: precio!,
        dias: dias!);
    if (err != null) {
      setState(() => _eN = err);
      return;
    }
    aviso(context, widget.servicio == null ? 'Servicio creado' : 'Servicio actualizado');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.servicio;
    return Pantalla(
      sup: s == null ? 'Nuevo' : 'Editar',
      titulo: 'Servicio',
      hijos: [
        Campo('Nombre', _nombre, hint: 'Cambio de pantalla', error: _eN),
        Campo('Categoría', _cat, hint: 'Pantalla, Batería, Software…', error: _eC),
        Campo('Precio base (\$)', _precio,
            hint: '900', tipo: const TextInputType.numberWithOptions(decimal: true), error: _eP),
        Campo('Tiempo estimado (días)', _dias,
            hint: '1', tipo: TextInputType.number, error: _eD),
      ],
      abajo: Column(mainAxisSize: MainAxisSize.min, children: [
        Boton('Guardar servicio', _guardar),
        if (s != null)
          Boton(s.activo ? 'Desactivar servicio' : 'Activar servicio', () {
            app.alternarServicio(s);
            aviso(context, s.activo ? 'Servicio activado' : 'Servicio desactivado');
            Navigator.pop(context);
          }, peligro: s.activo),
      ]),
    );
  }
}