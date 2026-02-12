import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kardexsmp/models/reporte_avanzado.dart';
import 'package:kardexsmp/models/traslado.dart';
import '../models/producto.dart';
import '../models/movimiento_kardex.dart';
import '../models/agencia.dart';
import '../models/departamento.dart';
import '../models/reporte.dart';
import '../models/usuario.dart';
import 'dart:io';

class ApiService {
  static String usuarioSesion = '';
  static String nombreCompletoSesion = '';
  static String rolSesion = '';
  static int? agenciaIdSesion;
  static String? agenciaNombreSesion;
  static bool puedeCambiarAgencia = false;
  static Agencia? agenciaSeleccionada; // Para manejar la agencia actual
  static Agencia? agenciaGlobal;

  static const String baseUrl = 'http://192.168.3.37:8000';

  // ========== AGENCIAS ==========
  static Future<List<Agencia>> getAgencias() async {
    final res = await http.get(Uri.parse('$baseUrl/agencias'));
    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((a) => Agencia.fromJson(a)).toList();
    }
    throw Exception('Error al cargar agencias: ${res.statusCode}');
  }

  // ========== PRODUCTOS ==========
  static Future<List<Producto>> getProductos({int? agenciaId}) async {
    final url = Uri.parse('$baseUrl/productos${agenciaId != null ? '?agencia_id=$agenciaId' : ''}');
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => Producto.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar productos');
    }
  }

  static Future<List<Departamento>> getDepartamentos() async {
    final url = Uri.parse('$baseUrl/departamentos');
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => Departamento.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar departamentos');
    }
  }

  static Future<void> crearProducto({
    required String codigo,
    required String nombre,
    required int stock,
    File? imagen,
    required int agenciaId,  // ✅ Ahora es REQUERIDO
  }) async {
    var uri = Uri.parse('$baseUrl/productos');
    var request = http.MultipartRequest('POST', uri);

    request.fields['codigo'] = codigo;
    request.fields['nombre'] = nombre;
    request.fields['stock'] = stock.toString();
    request.fields['usuario'] = usuarioSesion;  // ✅ IMPORTANTE
    request.fields['agencia_id'] = agenciaId.toString();  // ✅ SIEMPRE enviar

    if (imagen != null) {
      request.files.add(await http.MultipartFile.fromPath('imagen', imagen.path));
    }

    var response = await request.send();
    if (response.statusCode != 200 && response.statusCode != 201) {
      final error = await response.stream.bytesToString();
      throw Exception('Error al crear producto: $error');
    }
  }

  // ========== LOGIN ==========
  static Future<Map<String, dynamic>> login(String usuario, String password) async {
    final url = Uri.parse('$baseUrl/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'usuario': usuario,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      
      // Guardar sesión
      usuarioSesion = data['usuario'];
      nombreCompletoSesion = data['nombre_completo'] ?? usuario;
      rolSesion = data['rol'];
      agenciaIdSesion = data['agencia_id'];
      agenciaNombreSesion = data['agencia_nombre'];
      puedeCambiarAgencia = data['puede_cambiar_agencia'] ?? false;
      
      // Si el usuario tiene agencia asignada, establecerla globalmente
      if (agenciaIdSesion != null && !puedeCambiarAgencia) {
        agenciaGlobal = Agencia(
          id: agenciaIdSesion!,
          nombre: agenciaNombreSesion ?? 'Agencia ${agenciaIdSesion!}',
          codigo: '',
           activa: true,
        );
      }
      
      return data;
    } else {
      throw Exception('Credenciales incorrectas');
    }
  }

  // ========== USUARIOS ==========
  static Future<Map<String, dynamic>> actualizarUsuario({
    required int id,
    required String nombreCompleto,
    required String rol,
    int? agenciaId,
    bool activo = true,
  }) async {
    if (rolSesion != 'ADMIN') {
      throw Exception('No tienes permisos para actualizar usuarios');
    }
    final url = Uri.parse('$baseUrl/usuarios/$id');
    final request = http.MultipartRequest('PUT', url);
    
    request.fields['nombre_completo'] = nombreCompleto;
    request.fields['rol'] = rol;
    if (agenciaId != null) {
      request.fields['agencia_id'] = agenciaId.toString();
    }
    request.fields['activo'] = activo.toString();
    
    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    
    return json.decode(responseBody);
  }

  static Future<Map<String, dynamic>> crearUsuarioConRol(UsuarioCreate usuario) async {
    final url = Uri.parse('$baseUrl/usuarios');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(usuario.toJson()),
    );
    
    return json.decode(response.body);
  }
  // Verificar si el usuario puede editar productos
  static bool get puedeEditarProductos {
    return rolSesion != 'CONSULTOR';
  }

  // Verificar si puede hacer traslados
  static bool get puedeHacerTraslados {
    return rolSesion != 'CONSULTOR';
  }

  // Verificar si puede ver reportes
  static bool get puedeVerReportes {
    return rolSesion == 'ADMIN' || rolSesion == 'REPORTERO';
  }

  // Verificar si puede gestionar usuarios
  static bool get puedeGestionarUsuarios {
    return rolSesion == 'ADMIN';
  }

  // Verificar si puede cambiar de agencia
  static bool get puedeCambiarDeAgencia {
    return puedeCambiarAgencia;
  }
  static Agencia? getAgenciaActual() {
    if (agenciaGlobal != null) {
      return agenciaGlobal;
    }
    if (agenciaIdSesion != null && agenciaNombreSesion != null) {
      return Agencia(
        id: agenciaIdSesion!,
        nombre: agenciaNombreSesion!,
        codigo: '',
         activa: true,
      );
    }
    return null;
  }

  static Future<List<Usuario>> getUsuarios() async {
    if (rolSesion.isEmpty) {
      throw Exception('No hay sesión activa');
    }
    String url = '$baseUrl/usuarios';
    final queryParams = <String, String>{};
    
    queryParams['usuario_rol'] = rolSesion;
    if (agenciaIdSesion != null && rolSesion != 'ADMIN') {
      queryParams['usuario_agencia_id'] = agenciaIdSesion.toString();
    }
    
    final uri = Uri.parse(url).replace(queryParameters: queryParams);
    final response = await http.get(uri);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => Usuario.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar usuarios: ${response.statusCode}');
    }
  }

  static Future<void> eliminarUsuario(int id) async {
    await http.delete(Uri.parse('$baseUrl/usuarios/$id'));
  }

  // ========== CAMBIAR PASSWORD ==========
  static Future<bool> cambiarPassword(int usuarioId, String nuevaPass) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/usuarios/$usuarioId/password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nueva_password': nuevaPass,
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['ok'] ?? false;
      }
      return false;
    } catch (e) {
      print('Exception en cambiarPassword: $e');
      return false;
    }
  }

  // ========== KARDEX ==========
  static Future<void> registrarMovimiento({
    required int codigoProducto,
    required String tipo,
    required int cantidad,
    required String registradoPor,
    required String entregadoA,
    required int agenciaId,  // ✅ NUEVO CAMPO REQUERIDO
    String? observaciones,
  }) async {
    final url = Uri.parse('$baseUrl/kardex');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'producto_id': codigoProducto,
        'agencia_id': agenciaId,  // ✅ AGREGAR ESTO
        'tipo': tipo,
        'cantidad': cantidad,
        'registrado_por': registradoPor,
        'entregado_a': entregadoA,
        'observaciones': observaciones,
      }),
    );
    
    if (response.statusCode != 200) {
      throw Exception('Error al registrar movimiento: ${response.body}');
    }
  }

  static Future<List<MovimientoKardex>> getMovimientos({int? agenciaId}) async {
    final url = Uri.parse('$baseUrl/movimientos${agenciaId != null ? '?agencia_id=$agenciaId' : ''}');
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => MovimientoKardex.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar movimientos');
    }
  }

  // Reportes
// Pruebas de correo
static Future<Map<String, dynamic>> testConexionSMTP() async {
  try {
    final url = Uri.parse('$baseUrl/test-smtp');
    final response = await http.get(url);
    
    return json.decode(response.body);
  } catch (e) {
    return {'ok': false, 'msg': 'Error: $e'};
  }
}

static Future<Map<String, dynamic>> enviarCorreoPrueba(String email) async {
  try {
    final url = Uri.parse('$baseUrl/enviar-correo-prueba');
    final response = await http.post(
      url,
      body: {'email': email},
    );
    
    return json.decode(response.body);
  } catch (e) {
    return {'ok': false, 'msg': 'Error: $e'};
  }
}

// Reportes
static Future<ReporteInventario> getReporteInventario({int? agenciaId}) async {
  final url = Uri.parse('$baseUrl/reportes/inventario${agenciaId != null ? '?agencia_id=$agenciaId' : ''}');
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    return ReporteInventario.fromJson(json.decode(response.body));
  } else {
    throw Exception('Error al cargar reporte de inventario');
  }
}

static Future<ReporteMovimientos> getReporteMovimientos({
  int? agenciaId,
  String? fechaInicio,
  String? fechaFin,
}) async {
  String queryParams = '';
  if (agenciaId != null) queryParams += 'agencia_id=$agenciaId&';
  if (fechaInicio != null) queryParams += 'fecha_inicio=$fechaInicio&';
  if (fechaFin != null) queryParams += 'fecha_fin=$fechaFin&';
  
  if (queryParams.isNotEmpty) {
    queryParams = '?${queryParams.substring(0, queryParams.length - 1)}';
  }
  
  final url = Uri.parse('$baseUrl/reportes/movimientos$queryParams');
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    return ReporteMovimientos.fromJson(json.decode(response.body));
  } else {
    throw Exception('Error al cargar reporte de movimientos');
  }
}

static Future<List<ReporteDepartamento>> getReporteDepartamentos({int? agenciaId}) async {
  final url = Uri.parse('$baseUrl/reportes/departamentos${agenciaId != null ? '?agencia_id=$agenciaId' : ''}');
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body);
    return data.map((item) => ReporteDepartamento.fromJson(item)).toList();
  } else {
    throw Exception('Error al cargar reporte de departamentos');
  }
}


// ========== REPORTES AVANZADOS ==========

// 1. Stock Valorizado
static Future<StockValorizado> getStockValorizado({
  int? agenciaId,
  String? fechaCorte,  // 🔹 NUEVO
}) async {
  String queryParams = '';
  if (agenciaId != null) queryParams += 'agencia_id=$agenciaId&';
  if (fechaCorte != null) queryParams += 'fecha_corte=$fechaCorte&';
  
  if (queryParams.isNotEmpty) {
    queryParams = '?${queryParams.substring(0, queryParams.length - 1)}';
  }
  
  final url = Uri.parse('$baseUrl/reportes/stock-valorizado$queryParams');
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    return StockValorizado.fromJson(json.decode(response.body));
  } else {
    throw Exception('Error al cargar stock valorizado');
  }
}

static Future<List<ComparativoAgencia>> getComparativoAgencias({
  String? fechaInicio,  // 🔹 NUEVO
  String? fechaFin,     // 🔹 NUEVO
}) async {
  String queryParams = '';
  if (fechaInicio != null) queryParams += 'fecha_inicio=$fechaInicio&';
  if (fechaFin != null) queryParams += 'fecha_fin=$fechaFin&';
  
  if (queryParams.isNotEmpty) {
    queryParams = '?${queryParams.substring(0, queryParams.length - 1)}';
  }
  
  final url = Uri.parse('$baseUrl/reportes/comparativo-agencias$queryParams');
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body);
    return data.map((item) => ComparativoAgencia.fromJson(item)).toList();
  } else {
    throw Exception('Error al cargar comparativo de agencias');
  }
}

// 2. Rotación de Productos
static Future<ReporteRotacion> getReporteRotacion({
  int? agenciaId,
  String? fechaInicio,
  String? fechaFin,
}) async {
  String queryParams = '';
  if (agenciaId != null) queryParams += 'agencia_id=$agenciaId&';
  if (fechaInicio != null) queryParams += 'fecha_inicio=$fechaInicio&';
  if (fechaFin != null) queryParams += 'fecha_fin=$fechaFin&';
  
  if (queryParams.isNotEmpty) {
    queryParams = '?${queryParams.substring(0, queryParams.length - 1)}';
  }
  
  final url = Uri.parse('$baseUrl/reportes/rotacion$queryParams');
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    return ReporteRotacion.fromJson(json.decode(response.body));
  } else {
    throw Exception('Error al cargar reporte de rotación');
  }
}

// 3. Tendencia Mensual
static Future<TendenciaMensual> getTendenciaMensual({
  int? agenciaId,
  int meses = 12,
}) async {
  String queryParams = '?meses=$meses';
  if (agenciaId != null) queryParams += '&agencia_id=$agenciaId';
  
  final url = Uri.parse('$baseUrl/reportes/tendencia-mensual$queryParams');
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    return TendenciaMensual.fromJson(json.decode(response.body));
  } else {
    throw Exception('Error al cargar tendencia mensual');
  }
}

// 4. Top Productos
static Future<List<TopProducto>> getTopProductos({
  int? agenciaId,
  String tipo = 'salidas',
  String? fechaInicio,  // 🔹 NUEVO
  String? fechaFin,     // 🔹 NUEVO
}) async {
  String queryParams = '?tipo=$tipo';
  if (agenciaId != null) queryParams += '&agencia_id=$agenciaId';
  if (fechaInicio != null) queryParams += '&fecha_inicio=$fechaInicio';
  if (fechaFin != null) queryParams += '&fecha_fin=$fechaFin';
  
  final url = Uri.parse('$baseUrl/reportes/top-productos$queryParams');
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body);
    return data.map((item) => TopProducto.fromJson(item)).toList();
  } else {
    throw Exception('Error al cargar top productos');
  }
}

// ========== TRASLADOS ==========

static Future<Map<String, dynamic>> registrarTraslado({
  required int productoId,
  required int agenciaOrigenId,
  required int agenciaDestinoId,
  required int cantidad,
  required String registradoPor,
  String? observaciones,
}) async {
  try {
    final url = Uri.parse('$baseUrl/traslados');
    final request = http.MultipartRequest('POST', url);
    
    request.fields['producto_id'] = productoId.toString();
    request.fields['agencia_origen_id'] = agenciaOrigenId.toString();
    request.fields['agencia_destino_id'] = agenciaDestinoId.toString();
    request.fields['cantidad'] = cantidad.toString();
    request.fields['registrado_por'] = registradoPor;
    if (observaciones != null) {
      request.fields['observaciones'] = observaciones;
    }
    
    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    
    if (response.statusCode == 200) {
      return json.decode(responseBody);
    } else {
      throw Exception('Error al registrar traslado: ${responseBody}');
    }
  } catch (e) {
    throw Exception('Error de conexión: $e');
  }
}

static Future<List<Traslado>> getTraslados({
  int? agenciaId,
  String? fechaInicio,
  String? fechaFin,
}) async {
  String queryParams = '';
  if (agenciaId != null) queryParams += 'agencia_id=$agenciaId&';
  if (fechaInicio != null) queryParams += 'fecha_inicio=$fechaInicio&';
  if (fechaFin != null) queryParams += 'fecha_fin=$fechaFin&';
  
  if (queryParams.isNotEmpty) {
    queryParams = '?${queryParams.substring(0, queryParams.length - 1)}';
  }
  
  final url = Uri.parse('$baseUrl/traslados$queryParams');
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body);
    return data.map((item) => Traslado.fromJson(item)).toList();
  } else {
    throw Exception('Error al cargar traslados');
  }
}

// ========== REPORTE DE TRASLADOS ==========
static Future<ReporteTraslados> getReporteTraslados({
  int? agenciaId,
  String? fechaInicio,
  String? fechaFin,
}) async {
  String queryParams = '';
  if (agenciaId != null) queryParams += 'agencia_id=$agenciaId&';
  if (fechaInicio != null) queryParams += 'fecha_inicio=$fechaInicio&';
  if (fechaFin != null) queryParams += 'fecha_fin=$fechaFin&';
  
  if (queryParams.isNotEmpty) {
    queryParams = '?${queryParams.substring(0, queryParams.length - 1)}';
  }
  
  final url = Uri.parse('$baseUrl/reportes/traslados$queryParams');
  final response = await http.get(url);
  
  if (response.statusCode == 200) {
    return ReporteTraslados.fromJson(json.decode(response.body));
  } else {
    throw Exception('Error al cargar reporte de traslados');
  }
}

}
