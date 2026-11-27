import 'package:flutter/material.dart';
import '../core/navegacion.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';

class NotificacionesScreen extends StatelessWidget {
  const NotificacionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final lista = app.notificacionesVisibles;
        return Pantalla(
          sup: 'Avisos',
          titulo: 'Notificaciones',
          hijos: [
            if (lista.isEmpty)
              const Vacio('No tienes notificaciones', icono: Icons.notifications_none),
            for (final n in lista)
              Opacity(
                opacity: n.leida ? 0.6 : 1,
                child: Tarjeta(
                  onTap: () {
                    app.marcarLeida(n);
                    if (n.reparacion != null) abrirOrden(context, n.reparacion!);
                  },
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Row(children: [
                    if (!n.leida)
                      Container(
                        width: 9,
                        height: 9,
                        margin: const EdgeInsets.only(right: 10),
                        decoration:
                            const BoxDecoration(color: C.primario, shape: BoxShape.circle),
                      ),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(n.mensaje,
                            style: TextStyle(
                                fontWeight: n.leida ? FontWeight.w500 : FontWeight.w800,
                                fontSize: 16)),
                        Text(n.detalle, style: const TextStyle(color: C.tenue)),
                      ]),
                    ),
                    ChipEstado(n.hace, clave: n.tipo),
                  ]),
                ),
              ),
          ],
          abajo: lista.any((n) => !n.leida)
              ? Boton('Marcar todas como leídas', app.marcarTodasLeidas, secundario: true)
              : null,
        );
      },
    );
  }
}