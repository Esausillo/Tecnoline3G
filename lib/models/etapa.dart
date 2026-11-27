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

  /// Transiciones autorizadas desde esta etapa.
  List<Etapa> get siguientes => switch (this) {
        Etapa.recibido => [Etapa.enDiagnostico],
        Etapa.enDiagnostico => [Etapa.enReparacion],
        Etapa.enReparacion => [Etapa.enControlCalidad, Etapa.enDiagnostico],
        Etapa.enControlCalidad => [Etapa.listoParaEntrega, Etapa.enReparacion],
        Etapa.listoParaEntrega => [Etapa.entregado, Etapa.enReparacion],
        Etapa.entregado => [],
      };

  bool puedePasarA(Etapa e) => siguientes.contains(e);
}