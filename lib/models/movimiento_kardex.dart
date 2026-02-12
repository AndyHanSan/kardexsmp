class MovimientoKardex {
  final int id;
  final int productoId;
  final String productoNombre;
  final String tipo;          // ENTRADA o SALIDA
  final int cantidad;
  final DateTime fecha;
  final String usuario;       // quien ingreso o saco
  final String observaciones; // opcional

  MovimientoKardex({
    required this.id,
    required this.productoId,
    required this.productoNombre,
    required this.tipo,
    required this.cantidad,
    required this.fecha,
    required this.usuario,
    this.observaciones = '',
  });

  factory MovimientoKardex.fromJson(Map<String, dynamic> json) {
    return MovimientoKardex(
      id: json['id'],
      productoId: json['producto_id'],
      productoNombre: json['producto_nombre'] ?? '',
      tipo: json['tipo'],
      cantidad: json['cantidad'],
      fecha: DateTime.parse(json['fecha']),
      usuario: json['usuario'] ?? '',
      observaciones: json['observaciones'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'producto_id': productoId,
      'tipo': tipo,
      'cantidad': cantidad,
      'fecha': fecha.toIso8601String(),
      'usuario': usuario,
      'observaciones': observaciones,
    };
  }
}
