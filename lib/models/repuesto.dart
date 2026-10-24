/// Extra: el inventario de la pantalla "Repuestos" no está en el diagrama.
class Repuesto {
  String nombre;
  int stock, minimo;
  Repuesto({required this.nombre, required this.stock, this.minimo = 3});

  String get estado => stock <= minimo ? 'Bajo' : 'Disponible';
}