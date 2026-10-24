import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../models/etapa.dart';
import '../models/reparacion.dart';
import '../models/rol.dart';
import '../screens/cotizacion_screen.dart';
import '../screens/detalle_orden_screen.dart';
import '../screens/entrega_cobro_screen.dart';
import '../screens/seguimiento_screen.dart';

/// Abre la pantalla correcta según el ROL y el estado de la orden.
void abrirOrden(BuildContext context, Reparacion r) {
  final Widget destino;
  switch (app.rol) {
    case Rol.cliente:
      destino = (r.estatusActual == Etapa.enDiagnostico && r.cotizacionPendiente)
          ? CotizacionScreen(r)
          : SeguimientoScreen(r);
    case Rol.tecnico:
      destino = DetalleOrdenScreen(r);
    case Rol.admin:
      if (r.estatusActual == Etapa.enDiagnostico && r.cotizacionPendiente) {
        destino = CotizacionScreen(r);
      } else if (r.estatusActual == Etapa.listoParaEntrega) {
        destino = EntregaCobroScreen(r);
      } else {
        destino = DetalleOrdenScreen(r);
      }
  }
  Navigator.push(context, MaterialPageRoute(builder: (_) => destino));
}