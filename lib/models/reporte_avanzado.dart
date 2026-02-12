// lib/models/reporte_avanzado.dart
// Modelos para Reportes Avanzados - Kardex SMP

// ============================================
// 1. STOCK VALORIZADO
// ============================================
import 'dart:ui';

import 'package:flutter/material.dart';

class StockValorizado {
  final EstadisticasValorizadas estadisticas;
  final List<ProductoValorizado> productos;

  StockValorizado({
    required this.estadisticas,
    required this.productos,
  });

  factory StockValorizado.fromJson(Map<String, dynamic> json) {
    return StockValorizado(
      estadisticas: EstadisticasValorizadas.fromJson(json['estadisticas']),
      productos: (json['productos'] as List)
          .map((p) => ProductoValorizado.fromJson(p))
          .toList(),
    );
  }
}

class EstadisticasValorizadas {
  final int totalProductos;
  final int stockTotal;
  final double valorTotalInventario;
  final double promedioValorProducto;

  EstadisticasValorizadas({
    required this.totalProductos,
    required this.stockTotal,
    required this.valorTotalInventario,
    required this.promedioValorProducto,
  });

  factory EstadisticasValorizadas.fromJson(Map<String, dynamic> json) {
    return EstadisticasValorizadas(
      totalProductos: json['total_productos'],
      stockTotal: json['stock_total'],
      valorTotalInventario: json['valor_total_inventario'].toDouble(),
      promedioValorProducto: json['promedio_valor_producto'].toDouble(),
    );
  }
}

class ProductoValorizado {
  final int id;
  final String codigo;
  final String nombre;
  final int stock;
  final double precio;
  final double valorTotal;
  final String agenciaNombre;

  ProductoValorizado({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.stock,
    required this.precio,
    required this.valorTotal,
    required this.agenciaNombre,
  });

  factory ProductoValorizado.fromJson(Map<String, dynamic> json) {
    return ProductoValorizado(
      id: json['id'],
      codigo: json['codigo'],
      nombre: json['nombre'],
      stock: json['stock'],
      precio: json['precio'].toDouble(),
      valorTotal: json['valor_total'].toDouble(),
      agenciaNombre: json['agencia_nombre'],
    );
  }
}

// ============================================
// 2. ROTACIÓN DE PRODUCTOS
// ============================================
class ReporteRotacion {
  final EstadisticasRotacion estadisticas;
  final List<ProductoRotacion> productos;

  ReporteRotacion({
    required this.estadisticas,
    required this.productos,
  });

  factory ReporteRotacion.fromJson(Map<String, dynamic> json) {
    return ReporteRotacion(
      estadisticas: EstadisticasRotacion.fromJson(json['estadisticas']),
      productos: (json['productos'] as List)
          .map((p) => ProductoRotacion.fromJson(p))
          .toList(),
    );
  }
}

class EstadisticasRotacion {
  final int totalProductos;
  final double rotacionPromedio;
  final String periodo;

  EstadisticasRotacion({
    required this.totalProductos,
    required this.rotacionPromedio,
    required this.periodo,
  });

  factory EstadisticasRotacion.fromJson(Map<String, dynamic> json) {
    return EstadisticasRotacion(
      totalProductos: json['total_productos'],
      rotacionPromedio: json['rotacion_promedio'].toDouble(),
      periodo: json['periodo'],
    );
  }
}

class ProductoRotacion {
  final int id;
  final String codigo;
  final String nombre;
  final int stockActual;
  final String agenciaNombre;
  final int totalSalidas;
  final int totalEntradas;
  final int numMovimientos;
  final double rotacion;

  ProductoRotacion({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.stockActual,
    required this.agenciaNombre,
    required this.totalSalidas,
    required this.totalEntradas,
    required this.numMovimientos,
    required this.rotacion,
  });

  factory ProductoRotacion.fromJson(Map<String, dynamic> json) {
    return ProductoRotacion(
      id: json['id'],
      codigo: json['codigo'],
      nombre: json['nombre'],
      stockActual: json['stock_actual'],
      agenciaNombre: json['agencia_nombre'],
      totalSalidas: json['total_salidas'],
      totalEntradas: json['total_entradas'],
      numMovimientos: json['num_movimientos'],
      rotacion: json['rotacion'].toDouble(),
    );
  }

  // Nivel de rotación para mostrar colores
  String get nivelRotacion {
    if (rotacion >= 0.7) return 'ALTA';
    if (rotacion >= 0.4) return 'MEDIA';
    if (rotacion >= 0.1) return 'BAJA';
    return 'SIN MOVIMIENTO';
  }

  Color get colorRotacion {
    if (rotacion >= 0.7) return Colors.green;
    if (rotacion >= 0.4) return Colors.blue;
    if (rotacion >= 0.1) return Colors.orange;
    return Colors.red;
  }
  
}

// ============================================
// 3. TENDENCIA MENSUAL
// ============================================
class TendenciaMensual {
  final List<MesTendencia> tendencia;
  final int totalEntradas;
  final int totalSalidas;
  final int balanceTotal;

  TendenciaMensual({
    required this.tendencia,
    required this.totalEntradas,
    required this.totalSalidas,
    required this.balanceTotal,
  });

  factory TendenciaMensual.fromJson(Map<String, dynamic> json) {
    return TendenciaMensual(
      tendencia: (json['tendencia'] as List)
          .map((m) => MesTendencia.fromJson(m))
          .toList(),
      totalEntradas: json['total_entradas'],
      totalSalidas: json['total_salidas'],
      balanceTotal: json['balance_total'],
    );
  }
}

class MesTendencia {
  final String mes;
  final int entradas;
  final int salidas;
  final int balance;

  MesTendencia({
    required this.mes,
    required this.entradas,
    required this.salidas,
    required this.balance,
  });

  factory MesTendencia.fromJson(Map<String, dynamic> json) {
    return MesTendencia(
      mes: json['mes'],
      entradas: json['entradas'],
      salidas: json['salidas'],
      balance: json['balance'],
    );
  }

  // Formatear mes para mostrar
  String get mesFormateado {
    final partes = mes.split('-');
    if (partes.length == 2) {
      final meses = [
        'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
        'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
      ];
      final mesNum = int.parse(partes[1]) - 1;
      return '${meses[mesNum]} ${partes[0]}';
    }
    return mes;
  }
}

// ============================================
// 4. TOP PRODUCTOS
// ============================================
class TopProducto {
  final int id;
  final String codigo;
  final String nombre;
  final int stockActual;
  final String agenciaNombre;
  final int totalSalidas;
  final int totalEntradas;
  final int numMovimientos;
  final double rotacion;
  final dynamic indicador;

  TopProducto({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.stockActual,
    required this.agenciaNombre,
    required this.totalSalidas,
    required this.totalEntradas,
    required this.numMovimientos,
    required this.rotacion,
    required this.indicador,
  });

  factory TopProducto.fromJson(Map<String, dynamic> json) {
    return TopProducto(
      id: json['id'],
      codigo: json['codigo'],
      nombre: json['nombre'],
      stockActual: json['stock_actual'],
      agenciaNombre: json['agencia_nombre'],
      totalSalidas: json['total_salidas'],
      totalEntradas: json['total_entradas'],
      numMovimientos: json['num_movimientos'],
      rotacion: json['rotacion'].toDouble(),
      indicador: json['indicador'],
    );
  }
}

// ============================================
// 5. COMPARATIVO AGENCIAS
// ============================================
class ComparativoAgencia {
  final int id;
  final String nombre;
  final int totalProductos;
  final int stockTotal;
  final double valorInventario;
  final double porcentajeDelTotal;
  final int totalEntradas;
  final int totalSalidas;
  final int totalMovimientos;

  ComparativoAgencia({
    required this.id,
    required this.nombre,
    required this.totalProductos,
    required this.stockTotal,
    required this.valorInventario,
    required this.porcentajeDelTotal,
    required this.totalEntradas,
    required this.totalSalidas,
    required this.totalMovimientos,
  });

  factory ComparativoAgencia.fromJson(Map<String, dynamic> json) {
    return ComparativoAgencia(
      id: json['id'],
      nombre: json['nombre'],
      totalProductos: json['total_productos'],
      stockTotal: json['stock_total'],
      valorInventario: json['valor_inventario'].toDouble(),
      porcentajeDelTotal: json['porcentaje_del_total'].toDouble(),
      totalEntradas: json['total_entradas'],
      totalSalidas: json['total_salidas'],
      totalMovimientos: json['total_movimientos'],
    );
  }
}

// ============================================
// 6. REPORTE DE TRASLADOS
// ============================================
class ReporteTraslados {
  final EstadisticasTraslados estadisticas;
  final List<TopProductoTraslado> topProductos;
  final List<TrasladoPorAgencia> trasladosPorAgencia;
  final List<TendenciaTraslado> tendenciaMensual;

  ReporteTraslados({
    required this.estadisticas,
    required this.topProductos,
    required this.trasladosPorAgencia,
    required this.tendenciaMensual,
  });

  factory ReporteTraslados.fromJson(Map<String, dynamic> json) {
    return ReporteTraslados(
      estadisticas: EstadisticasTraslados.fromJson(json['estadisticas']),
      topProductos: (json['top_productos'] as List)
          .map((p) => TopProductoTraslado.fromJson(p))
          .toList(),
      trasladosPorAgencia: (json['traslados_por_agencia'] as List)
          .map((t) => TrasladoPorAgencia.fromJson(t))
          .toList(),
      tendenciaMensual: (json['tendencia_mensual'] as List)
          .map((t) => TendenciaTraslado.fromJson(t))
          .toList(),
    );
  }
}

class EstadisticasTraslados {
  final int totalTraslados;
  final int totalUnidades;
  final int productosTrasladados;

  EstadisticasTraslados({
    required this.totalTraslados,
    required this.totalUnidades,
    required this.productosTrasladados,
  });

  factory EstadisticasTraslados.fromJson(Map<String, dynamic> json) {
    return EstadisticasTraslados(
      totalTraslados: json['total_traslados'],
      totalUnidades: json['total_unidades'],
      productosTrasladados: json['productos_trasladados'],
    );
  }
}

class TopProductoTraslado {
  final int id;
  final String codigo;
  final String nombre;
  final int vecesTrasladado;
  final int totalUnidades;
  final String agenciaOrigen;   // ✅ NUEVO
  final String agenciaDestino;  // ✅ NUEVO
  final int origenId;
  final int destinoId;

  TopProductoTraslado({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.vecesTrasladado,
    required this.totalUnidades,
    required this.agenciaOrigen,    // ✅ NUEVO
    required this.agenciaDestino,   // ✅ NUEVO
    required this.origenId,
    required this.destinoId,
  });

  factory TopProductoTraslado.fromJson(Map<String, dynamic> json) {
    return TopProductoTraslado(
      id: json['id'],
      codigo: json['codigo'],
      nombre: json['nombre'],
      vecesTrasladado: json['veces_trasladado'],
      totalUnidades: json['total_unidades'],
      agenciaOrigen: json['agencia_origen'] ?? 'Desconocido',      // ✅ NUEVO
      agenciaDestino: json['agencia_destino'] ?? 'Desconocido',   // ✅ NUEVO
      origenId: json['origen_id'],
      destinoId: json['destino_id'],
    );
  }
}


class TrasladoPorAgencia {
  final String agenciaOrigen;
  final String agenciaDestino;
  final int totalTraslados;
  final int totalUnidades;

  TrasladoPorAgencia({
    required this.agenciaOrigen,
    required this.agenciaDestino,
    required this.totalTraslados,
    required this.totalUnidades,
  });

  factory TrasladoPorAgencia.fromJson(Map<String, dynamic> json) {
    return TrasladoPorAgencia(
      agenciaOrigen: json['agencia_origen'],
      agenciaDestino: json['agencia_destino'],
      totalTraslados: json['total_traslados'],
      totalUnidades: json['total_unidades'],
    );
  }
}

class TendenciaTraslado {
  final String mes;
  final int totalTraslados;
  final int totalUnidades;

  TendenciaTraslado({
    required this.mes,
    required this.totalTraslados,
    required this.totalUnidades,
  });

  factory TendenciaTraslado.fromJson(Map<String, dynamic> json) {
    return TendenciaTraslado(
      mes: json['mes'],
      totalTraslados: json['total_traslados'],
      totalUnidades: json['total_unidades'],
    );
  }
  
  String get mesFormateado {
    final partes = mes.split('-');
    if (partes.length == 2) {
      final meses = [
        'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
        'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
      ];
      final mesNum = int.parse(partes[1]) - 1;
      return '${meses[mesNum]} ${partes[0]}';
    }
    return mes;
  }
}