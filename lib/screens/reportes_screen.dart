import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/etapa.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});
  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  static const _periodos = ['Semana', 'Hoy', 'Mes'];
  static const _alturas = [0.45, 0.70, 0.55, 0.90, 0.80, 0.40, 0.20]; // demo
  static const _dias = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  int _p = 0;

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
    final ahora = DateTime.now();
    final desde = switch (_p) {
      1 => DateTime(ahora.year, ahora.month, ahora.day),
      2 => ahora.subtract(const Duration(days: 30)),
      _ => ahora.subtract(const Duration(days: 7)),
    };
    final enPeriodo = app.reparaciones.where((r) => r.fechaIngreso.isAfter(desde)).toList();
    final ingresos = enPeriodo.fold<double>(0, (s, r) => s + r.anticipo);
    final entregados = enPeriodo.where((r) => r.estatusActual == Etapa.entregado).length;
    final etiqueta = ['de la semana', 'del día', 'del mes'][_p];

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
            Text('Ingresos $etiqueta', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            Text(money(ingresos),
                style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800)),
          ]),
        ),
        Tarjeta(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
          child: SizedBox(
            height: 170,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 7; i++)
                  Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Container(
                      width: 38,
                      height: 130 * _alturas[i],
                      decoration: BoxDecoration(
                          color: C.primario, borderRadius: BorderRadius.circular(8)),
                    ),
                    const SizedBox(height: 8),
                    Text(_dias[i], style: const TextStyle(color: C.tenue, fontSize: 13)),
                  ]),
              ],
            ),
          ),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _cuenta(enPeriodo.length, 'Recibidos'),
          const SizedBox(width: 10),
          _cuenta(entregados, 'Entregados'),
        ]),
        Boton('Exportar reporte (PDF)', () => aviso(context, 'Reporte exportado'),
            secundario: true),
      ],
    );
  }
}