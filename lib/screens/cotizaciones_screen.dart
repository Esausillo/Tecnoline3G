import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../models/cotizacion.dart';
import '../models/rol.dart';
import 'cotizador_screen.dart';

class CotizacionesScreen extends StatelessWidget {
  const CotizacionesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final lista = app.cotizacionesVisibles;
        final admin = app.rol.esAdmin;
        return Pantalla(
          sup: admin ? 'Administración' : 'Mis solicitudes',
          titulo: admin ? 'Cotizaciones solicitadas' : 'Mis cotizaciones',
          hijos: [
            if (lista.isEmpty)
              const Vacio('Aún no hay cotizaciones', icono: Icons.request_quote_outlined),
            for (final q in lista)
              Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => CotizacionDetalleScreen(q))),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${q.tipoEquipo} · ${q.categoriaFalla}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(admin ? '${q.cliente.nombre} · ${fecha(q.fecha)}' : fecha(q.fecha),
                          style: const TextStyle(color: C.tenue)),
                      Text('${money(q.costoMin)} – ${money(q.costoMax)}',
                          style: const TextStyle(color: C.tenue)),
                    ]),
                  ),
                  ChipEstado(q.estado.nombre),
                ]),
              ),
          ],
          abajo: app.rol.solicitarCotizacion
              ? Boton('+ Nueva cotización', () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CotizadorScreen())))
              : null,
        );
      },
    );
  }
}

class CotizacionDetalleScreen extends StatelessWidget {
  final Cotizacion q;
  const CotizacionDetalleScreen(this.q, {super.key});

  Widget _fila(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a, style: const TextStyle(color: C.tenue)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(b,
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Pantalla(
        sup: 'Cotización',
        titulo: '${q.tipoEquipo} · ${q.categoriaFalla}',
        hijos: [
          Tarjeta(
            child: Column(children: [
              _fila('Fecha', fecha(q.fecha)),
              _fila('Cliente', q.cliente.nombre),
              _fila('Falla', q.descripcion),
              _fila('Servicio base', q.servicio.nombre),
              _fila('Costo mínimo', money(q.costoMin)),
              _fila('Costo máximo', money(q.costoMax)),
              _fila('Tiempo estimado', q.tiempoEstimado),
              _fila('Estado', q.estado.nombre),
            ]),
          ),
          const Tarjeta(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Text(
                'Cotización orientativa y no vinculante. El costo final se confirma después del diagnóstico.',
                style: TextStyle(color: C.tenue)),
          ),
        ],
        abajo: (app.rol.esAdmin && q.estado == EstadoCotizacion.solicitada)
            ? Boton('Marcar como atendida', () {
                app.marcarCotizacionAtendida(q);
                aviso(context, 'Cotización marcada como atendida');
              })
            : null,
      ),
    );
  }
}