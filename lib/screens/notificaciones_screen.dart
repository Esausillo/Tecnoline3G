import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';

class NotificacionesScreen extends StatelessWidget {
  const NotificacionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Pantalla(
        sup: 'Avisos',
        titulo: 'Notificaciones',
        hijos: [
          for (final n in app.notificaciones)
            Opacity(
              opacity: n.leida ? 0.6 : 1,
              child: Tarjeta(
                onTap: () => app.marcarLeida(n),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(n.mensaje,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(n.detalle, style: const TextStyle(color: C.tenue)),
                    ]),
                  ),
                  ChipEstado(n.hace, clave: n.tipo),
                ]),
              ),
            ),
          const Tarjeta(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Center(
              child: Text('El cliente recibe un aviso en cada cambio de estado.',
                  textAlign: TextAlign.center, style: TextStyle(color: C.tenue)),
            ),
          ),
        ],
      ),
    );
  }
}