import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/cotizacion.dart';

class CotizadorScreen extends StatefulWidget {
  const CotizadorScreen({super.key});
  @override
  State<CotizadorScreen> createState() => _CotizadorScreenState();
}

class _CotizadorScreenState extends State<CotizadorScreen> {
  static const _tipos = ['Celular', 'Laptop', 'PC', 'Tablet'];
  int _tipo = 0;
  String? _categoria, _eCat, _eDesc;
  final _desc = TextEditingController();
  Cotizacion? _q;

  void _calcular() {
    setState(() {
      _eCat = _categoria == null ? 'Elige la categoría de la falla' : null;
      _eDesc = _desc.text.trim().length < 5 ? 'Describe la falla (mín. 5 caracteres)' : null;
    });
    if (_eCat != null || _eDesc != null) return;
    final cli = app.usuario?.cliente;
    if (cli == null) {
      aviso(context, 'Solo los clientes pueden solicitar cotizaciones');
      return;
    }
    setState(() => _q = app.estimar(
        tipo: _tipos[_tipo],
        categoria: _categoria!,
        descripcion: _desc.text.trim(),
        cliente: cli));
  }

  void _solicitar() {
    app.solicitarCotizacion(_q!);
    aviso(context, 'Cotización solicitada');
    setState(() {
      _q = null;
      _desc.clear();
      _categoria = null;
    });
  }

  Widget _fila(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(a, style: const TextStyle(color: C.tenue)),
          Flexible(
            child: Text(b,
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final q = _q;
    return Pantalla(
      sup: 'Cotizador',
      titulo: 'Cotiza tu reparación',
      hijos: [
        const Text('Tipo de equipo',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < _tipos.length; i++)
            Pildora(_tipos[i], _tipo == i, () => setState(() {
                  _tipo = i;
                  _q = null;
                })),
        ]),
        const SizedBox(height: 16),
        if (app.categoriasFalla.isEmpty)
          const Tarjeta(
            child: Text('El taller aún no tiene servicios cargados, así que no se puede cotizar.',
                style: TextStyle(color: C.tenue)),
          ),
        Desplegable<String>(
          'Categoría de la falla',
          _categoria,
          [
            for (final c in app.categoriasFalla)
              DropdownMenuItem<String>(value: c, child: Text(c)),
          ],
          (v) => setState(() {
            _categoria = v;
            _q = null;
          }),
          error: _eCat,
        ),
        Campo('Descripción de la falla', _desc,
            hint: 'Ej. Se cayó y la pantalla no responde',
            lineas: 2,
            error: _eDesc,
            onChanged: (_) => _q = null),
        Boton('Calcular estimado', _calcular),
        if (q != null)
          Tarjeta(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Estimación',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              _fila('Servicio base', q.servicio.nombre),
              _fila('Costo mínimo', money(q.costoMin)),
              _fila('Costo máximo', money(q.costoMax)),
              _fila('Tiempo estimado', q.tiempoEstimado),
            ]),
          ),
        const Tarjeta(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Text(
              'Esta cotización es orientativa y no vinculante. El costo final se confirma después del diagnóstico.',
              style: TextStyle(color: C.tenue)),
        ),
        if (q != null) Boton('Solicitar cotización', _solicitar),
      ],
    );
  }
}