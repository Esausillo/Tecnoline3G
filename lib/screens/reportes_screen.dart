import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});
  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  static const _periodos = ['Semana', 'Hoy', 'Mes'];
  static const _etiquetas = ['de los últimos 7 días', 'de hoy', 'de los últimos 30 días'];
  static const _letras = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  int _p = 0;

  /// Dinero cobrado: el anticipo el día del ingreso y el saldo el día de la entrega.
  List<(DateTime, double)> _movimientos() {
    final m = <(DateTime, double)>[];
    for (final r in app.reparaciones) {
      final inicial = r.anticipo - r.cobradoEntrega;
      if (inicial > 0) m.add((r.fechaIngreso, inicial));
      if (r.cobradoEntrega > 0 && r.fechaEntrega != null) {
        m.add((r.fechaEntrega!, r.cobradoEntrega));
      }
    }
    return m;
  }

  Widget _cuenta(int n, String t) => Expanded(
        child: Tarjeta(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(n.toString().padLeft(2, '0'),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            Text(t, style: const TextStyle(color: C.tenue)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final hoy = soloDia(ahoraMx());
        final desde = switch (_p) {
          1 => hoy,
          2 => hoy.subtract(const Duration(days: 29)),
          _ => hoy.subtract(const Duration(days: 6)),
        };
        final movs = _movimientos();
        final ingresos =
            movs.where((m) => !m.$1.isBefore(desde)).fold(0.0, (s, m) => s + m.$2);
        final recibidos =
            app.reparaciones.where((r) => !r.fechaIngreso.isBefore(desde)).length;
        final entregados = app.reparaciones
            .where((r) => r.fechaEntrega != null && !r.fechaEntrega!.isBefore(desde))
            .length;
        final dias = [for (var i = 6; i >= 0; i--) hoy.subtract(Duration(days: i))];
        final totales = [
          for (final d in dias)
            movs.where((m) => mismoDia(m.$1, d)).fold(0.0, (s, m) => s + m.$2)
        ];
        final maxV = totales.fold(0.0, (a, b) => b > a ? b : a);

        return Pantalla(
          sup: 'Negocio',
          titulo: 'Reportes',
          hijos: [
            Wrap(spacing: 8, children: [
              for (var i = 0; i < _periodos.length; i++)
                Pildora(_periodos[i], _p == i, () => setState(() => _p = i)),
            ]),
            const SizedBox(height: 14),
            Tarjeta(
              padding: const EdgeInsets.all(22),
              gradiente: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [C.primario, Color(0xFF4A22B8)]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Ingresos ${_etiquetas[_p]}',
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 4),
                Text(money(ingresos),
                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800)),
              ]),
            ),
            Tarjeta(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Últimos 7 días',
                    style: TextStyle(color: C.tenue, fontSize: 12)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 160,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  height: maxV == 0 ? 4 : 4 + 120 * (totales[i] / maxV),
                                  decoration: BoxDecoration(
                                      color: totales[i] > 0 ? C.primario : C.borde,
                                      borderRadius: BorderRadius.circular(8)),
                                ),
                                const SizedBox(height: 8),
                                Text(_letras[dias[i].weekday - 1],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: C.tenue, fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ]),
            ),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _cuenta(recibidos, 'Recibidos'),
              const SizedBox(width: 10),
              _cuenta(entregados, 'Entregados'),
            ]),
            Boton('Exportar reporte (PDF)', () => aviso(context, 'Reporte exportado'),
                secundario: true),
          ],
        );
      },
    );
  }
}