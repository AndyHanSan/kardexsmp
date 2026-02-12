class Producto {
  final int id;
  final String codigo;
  final String nombre;
  final int stock;
  final String creadoPor;
  final String? imagen;
  final DateTime fechaCreacion;
  // Campos opcionales para agencia (pueden ser null al inicio)
  final int? agenciaId;
  final String? agenciaNombre;

  Producto({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.stock,
    required this.creadoPor,
    this.imagen,
    required this.fechaCreacion,
    this.agenciaId,
    this.agenciaNombre,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'],
      codigo: json['codigo'],
      nombre: json['nombre'],
      stock: json['stock'],
      creadoPor: json['creado_por'] ?? 'admin',
      imagen: json['imagen'],
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
      agenciaId: json['agencia_id'],
      agenciaNombre: json['agencia_nombre'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'codigo': codigo,
      'nombre': nombre,
      'stock': stock,
      'creado_por': creadoPor,
      'imagen': imagen,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'agencia_id': agenciaId,
      'agencia_nombre': agenciaNombre,
    };
  }
}