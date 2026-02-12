class Traslado {
  final int id;
  final String codigoProducto;
  final String productoNombre;
  final int cantidad;
  final String agenciaOrigen;
  final String agenciaDestino;
  final String registradoPor;
  final String? observaciones;
  final DateTime fecha;

  Traslado({
    required this.id,
    required this.codigoProducto,
    required this.productoNombre,
    required this.cantidad,
    required this.agenciaOrigen,
    required this.agenciaDestino,
    required this.registradoPor,
    this.observaciones,
    required this.fecha,
  });

  factory Traslado.fromJson(Map<String, dynamic> json) {
    return Traslado(
      id: json['id'],
      codigoProducto: json['codigo_producto'],
      productoNombre: json['producto_nombre'],
      cantidad: json['cantidad'],
      agenciaOrigen: json['agencia_origen'],
      agenciaDestino: json['agencia_destino'],
      registradoPor: json['registrado_por'],
      observaciones: json['observaciones'],
      fecha: DateTime.parse(json['fecha']),
    );
  }
}