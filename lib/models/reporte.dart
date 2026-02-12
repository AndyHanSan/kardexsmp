class ReporteInventario {
  final EstadisticasInventario estadisticas;
  final List<ProductoReporte> productos;

  ReporteInventario({
    required this.estadisticas,
    required this.productos,
  });

  factory ReporteInventario.fromJson(Map<String, dynamic> json) {
    return ReporteInventario(
      estadisticas: EstadisticasInventario.fromJson(json['estadisticas']),
      productos: (json['productos'] as List)
          .map((item) => ProductoReporte.fromJson(item))
          .toList(),
    );
  }
}

class EstadisticasInventario {
  final int totalProductos;
  final int totalStock;
  final int productosBajoStock;
  final double porcentajeBajoStock;

  EstadisticasInventario({
    required this.totalProductos,
    required this.totalStock,
    required this.productosBajoStock,
    required this.porcentajeBajoStock,
  });

  factory EstadisticasInventario.fromJson(Map<String, dynamic> json) {
    return EstadisticasInventario(
      totalProductos: json['total_productos'],
      totalStock: json['total_stock'],
      productosBajoStock: json['productos_bajo_stock'],
      porcentajeBajoStock: (json['porcentaje_bajo_stock'] as num).toDouble(),
    );
  }
}

class ProductoReporte {
  final int id;
  final String codigo;
  final String nombre;
  final int stock;
  final String agenciaNombre;
  final String creadoPor;
  final String fechaCreacion;
  final int totalMovimientos;
  final String? ultimoMovimiento;
  final String nivelStock;

  ProductoReporte({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.stock,
    required this.agenciaNombre,
    required this.creadoPor,
    required this.fechaCreacion,
    required this.totalMovimientos,
    this.ultimoMovimiento,
    required this.nivelStock,
  });

  factory ProductoReporte.fromJson(Map<String, dynamic> json) {
    return ProductoReporte(
      id: json['id'],
      codigo: json['codigo'],
      nombre: json['nombre'],
      stock: json['stock'],
      agenciaNombre: json['agencia_nombre'],
      creadoPor: json['creado_por'],
      fechaCreacion: json['fecha_creacion'],
      totalMovimientos: json['total_movimientos'],
      ultimoMovimiento: json['ultimo_movimiento'],
      nivelStock: json['nivel_stock'],
    );
  }
}

// Modelo para reporte de movimientos
class ReporteMovimientos {
  final EstadisticasMovimientos estadisticas;
  final List<MovimientoReporte> movimientos;

  ReporteMovimientos({
    required this.estadisticas,
    required this.movimientos,
  });

  factory ReporteMovimientos.fromJson(Map<String, dynamic> json) {
    return ReporteMovimientos(
      estadisticas: EstadisticasMovimientos.fromJson(json['estadisticas']),
      movimientos: (json['movimientos'] as List)
          .map((item) => MovimientoReporte.fromJson(item))
          .toList(),
    );
  }
}

class EstadisticasMovimientos {
  final int totalMovimientos;
  final int totalEntradas;
  final int totalSalidas;
  final int balance;

  EstadisticasMovimientos({
    required this.totalMovimientos,
    required this.totalEntradas,
    required this.totalSalidas,
    required this.balance,
  });

  factory EstadisticasMovimientos.fromJson(Map<String, dynamic> json) {
    return EstadisticasMovimientos(
      totalMovimientos: json['total_movimientos'],
      totalEntradas: json['total_entradas'],
      totalSalidas: json['total_salidas'],
      balance: json['balance'],
    );
  }
}

class MovimientoReporte {
  final int id;
  final String tipo;
  final int cantidad;
  final DateTime fecha;
  final String productoNombre;
  final String productoCodigo;
  final String agenciaNombre;
  final String registradoPor;
  final String entregadoA;
  final String? observaciones;

  MovimientoReporte({
    required this.id,
    required this.tipo,
    required this.cantidad,
    required this.fecha,
    required this.productoNombre,
    required this.productoCodigo,
    required this.agenciaNombre,
    required this.registradoPor,
    required this.entregadoA,
    this.observaciones,
  });

  factory MovimientoReporte.fromJson(Map<String, dynamic> json) {
    return MovimientoReporte(
      id: json['id'],
      tipo: json['tipo'],
      cantidad: json['cantidad'],
      fecha: DateTime.parse(json['fecha']),
      productoNombre: json['producto_nombre'],
      productoCodigo: json['producto_codigo'],
      agenciaNombre: json['agencia_nombre'],
      registradoPor: json['registrado_por'],
      entregadoA: json['entregado_a'],
      observaciones: json['observaciones'],
    );
  }
}

// Modelo para reporte de departamentos
class ReporteDepartamento {
  final String departamento;
  final int totalMovimientos;
  final int totalSalidas;
  final int totalEntradas;

  ReporteDepartamento({
    required this.departamento,
    required this.totalMovimientos,
    required this.totalSalidas,
    required this.totalEntradas,
  });

  factory ReporteDepartamento.fromJson(Map<String, dynamic> json) {
    return ReporteDepartamento(
      departamento: json['departamento'],
      totalMovimientos: json['total_movimientos'],
      totalSalidas: json['total_salidas'],
      totalEntradas: json['total_entradas'],
    );
  }
}