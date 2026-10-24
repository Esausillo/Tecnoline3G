import 'package:flutter/material.dart';
import '../core/navegacion.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import 'registrar_equipo_screen.dart';
import '../models/rol.dart';

class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  Widget _stat(int n, String t) => Expanded(
        child: Tarjeta(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$n', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            Text(t, style: const TextStyle(color: C.tenue)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final recientes = [...app.visibles]
          ..sort((a, b) => b.fechaIngreso.compareTo(a.fechaIngreso));
        final nombre = (app.usuario?.nombre ?? '').split(' ').first;
        return Pantalla(
          cabecera: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Align(alignment: Alignment.centerLeft, child: const Logo(tam: 64)),
          ),
          titulo: 'Hola, $nombre',
          hijos: [
            Tarjeta(
              padding: const EdgeInsets.all(22),
              gradiente: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [C.primario, Color(0xFF4A22B8)]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Equipos en taller', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text('${app.enTaller}',
                    style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w800)),
              ]),
            ),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _stat(app.nDiagnostico, 'Diagnóstico'),
              const SizedBox(width: 10),
              _stat(app.nReparando, 'Reparando'),
              const SizedBox(width: 10),
              _stat(app.nListos, 'Listos'),
            ]),
            if (app.rol.registrarEquipos)
              Boton('+ Registrar equipo', () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const RegistrarEquipoScreen()));
              }),
            const SizedBox(height: 8),
            const Text('Recientes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (final r in recientes.take(3))
              FilaReparacion(r, largo: true, onTap: () => abrirOrden(context, r)),
          ],
        );
      },
    );
  }
}