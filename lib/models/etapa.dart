enum Etapa {
  recibido,
  enDiagnostico,
  enReparacion,
  enControlCalidad,
  listoParaEntrega,
  entregado,
}

extension EtapaX on Etapa {
  String get nombre => switch (this) {
        Etapa.recibido => 'Recibido',
        Etapa.enDiagnostico => 'En diagnóstico',
        Etapa.enReparacion => 'En reparación',
        Etapa.enControlCalidad => 'En control de calidad',
        Etapa.listoParaEntrega => 'Listo para entrega',
        Etapa.entregado => 'Entregado',
      };
}