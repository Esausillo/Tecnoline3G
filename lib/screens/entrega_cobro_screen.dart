import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/reparacion.dart';

class EntregaCobroScreen extends StatefulWidget {
  final Reparacion r;
  const EntregaCobroScreen(this.r, {super.key});
  @override
  State<EntregaCobroScreen> createState() => _EntregaCobroScreenState();
}

class _EntregaCobroScreenState extends State<EntregaCobroScreen> {
  static const _metodos = ['Efectivo', 'Tarjeta', 'Transferencia'];
  int _m = 0;
  bool _reviso = true, _firmado = false;

  Widget _fila(String a, double v, {bool fuerte = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(a,
              style: TextStyle(
                  color: fuerte ? Colors.white : C.tenue,
                  fontSize: fuerte ? 20 : 16,
                  fontWeight: fuerte ? FontWeight.w800 : FontWeight.w500)),
          Text(money(v),
              style: TextStyle(
                  fontSize: fuerte ? 20 : 16,
                  fontWeight: fuerte ? FontWeight.w800 : FontWeight.w700)),
        ]),
      );

  void _registrar() {
    if (!_reviso) return aviso(context, 'Confirma que el cliente revisó el equipo');
    if (!_firmado) return aviso(context, 'Falta la firma del cliente');
    app.registrarEntrega(widget.r);
    aviso(context, 'Entrega registrada · recibo generado (${_metodos[_m]})');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    return Pantalla(
      sup: 'Orden ${r.folio}',
      titulo: 'Entrega y cobro',
      hijos: [
        Tarjeta(
          child: Column(children: [
            _fila('Total', r.costoTotal),
            _fila('Anticipo', r.anticipo),
            _fila('Saldo', r.calcularSaldo(), fuerte: true),
          ]),
        ),
        const Text('Método de pago',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          for (var i = 0; i < _metodos.length; i++)
            Pildora(_metodos[i], _m == i, () => setState(() => _m = i)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Checkbox(
            value: _reviso,
            activeColor: const Color(0xFF1677FF),
            onChanged: (v) => setState(() => _reviso = v ?? false),
          ),
          const Text('El cliente revisó el equipo'),
        ]),
        const SizedBox(height: 6),
        CajaPunteada(
          alto: 130,
          child: _PadFirma(alCambiar: (f) => _firmado = f),
        ),
      ],
      abajo: Boton('Registrar entrega y generar recibo', _registrar),
    );
  }
}

class _PadFirma extends StatefulWidget {
  final ValueChanged<bool> alCambiar;
  const _PadFirma({required this.alCambiar});
  @override
  State<_PadFirma> createState() => _PadFirmaState();
}

class _PadFirmaState extends State<_PadFirma> {
  final List<Offset?> _pts = [];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (d) {
        setState(() => _pts.add(d.localPosition));
        widget.alCambiar(true);
      },
      onPanUpdate: (d) => setState(() => _pts.add(d.localPosition)),
      onPanEnd: (_) => setState(() => _pts.add(null)),
      child: CustomPaint(
        painter: _Trazo(_pts),
        child: Center(
          child: _pts.isEmpty
              ? const Text('Firma del cliente', style: TextStyle(color: C.tenue))
              : const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _Trazo extends CustomPainter {
  final List<Offset?> p;
  _Trazo(this.p);

  @override
  void paint(Canvas canvas, Size size) {
    final pin = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < p.length - 1; i++) {
      final a = p[i], b = p[i + 1];
      if (a != null && b != null) canvas.drawLine(a, b, pin);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}