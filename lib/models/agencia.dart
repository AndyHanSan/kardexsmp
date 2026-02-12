class Agencia {
  final int id;
  final String nombre;
  final String codigo;
  final String? direccion;
  final String? telefono;
  final bool activa;

  Agencia({
    required this.id,
    required this.nombre,
    required this.codigo,
    this.direccion,
    this.telefono,
    required this.activa,
  });

  factory Agencia.fromJson(Map<String, dynamic> json) {
    return Agencia(
      id: json['id'],
      nombre: json['nombre'],
      codigo: json['codigo'],
      direccion: json['direccion'],
      telefono: json['telefono'],
      activa: json['activa'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'codigo': codigo,
      'direccion': direccion,
      'telefono': telefono,
      'activa': activa,
    };
  }
}