import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../models/etapa.dart';
import '../models/reparacion.dart';
import '../models/rol.dart';
import '../screens/cotizacion_screen.dart';
import '../screens/detalle_orden_screen.dart';
import '../screens/seguimiento_screen.dart';

/// Cliente: seguimiento (o aprobar cotización). Técnico y admin: detalle y actualización.
void abrirOrden(BuildContext context, Reparacion r) {
  final Widget destino = app.rol == Rol.cliente
      ? ((r.estatusActual == Etapa.enDiagnostico && r.cotizacionPendiente)
          ? CotizacionScreen(r)
          : SeguimientoScreen(r))
      : DetalleOrdenScreen(r);
  Navigator.push(context, MaterialPageRoute(builder: (_) => destino));
}