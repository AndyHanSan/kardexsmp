import 'package:flutter/material.dart';
import 'package:kardexsmp/services/download_service.dart';
import '../services/api_service.dart';
import '../models/reporte.dart';
import '../main.dart';

class ReportesScreen extends StatefulWidget {
  @override
  _ReportesScreenState createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ReporteInventario? _reporteInventario;
  ReporteMovimientos? _reporteMovimientos;
  List<ReporteDepartamento> _reporteDepartamentos = [];
  bool _loadingInventario = false;
  bool _loadingMovimientos = false;
  bool _loadingDepartamentos = false;
  
  DateTime? _fechaInicio;
  DateTime? _fechaFin;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _cargarReportes();
  }

  Future<void> _descargarReporteInventario() async {
  if (agenciaGlobal == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Debes seleccionar una agencia primero'),
        backgroundColor: Colors.orange[800],
      ),
    );
    return;
  }

  // Mostrar diálogo de confirmación
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Descargar Reporte'),
      content: Text('¿Deseas descargar el reporte de inventario en formato CSV?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            
            // Mostrar snackbar de progreso
            final snackBar = SnackBar(
              content: Row(
                children: [
                  CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                  SizedBox(width: 16),
                  Text('Descargando reporte...'),
                ],
              ),
              backgroundColor: Color(0xFF2E7D32),
              duration: Duration(minutes: 1), // Largo para permitir descarga
            );
            
            ScaffoldMessenger.of(context).showSnackBar(snackBar);
            
            try {
              await DownloadService.downloadInventario(
                agenciaId: agenciaGlobal!.id,
                onSuccess: (message) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ Descarga iniciada'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                onError: (error) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ $error'),
                      backgroundColor: Colors.red,
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
              );
            } catch (e) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF2E7D32),
          ),
          child: Text('Descargar'),
        ),
      ],
    ),
  );
}

Future<void> _descargarReporteMovimientos() async {
  if (agenciaGlobal == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Debes seleccionar una agencia primero'),
        backgroundColor: Colors.orange[800],
      ),
    );
    return;
  }

  if (_fechaInicio == null || _fechaFin == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selecciona un rango de fechas primero'),
        backgroundColor: Colors.orange[800],
      ),
    );
    return;
  }

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Descargar Reporte'),
      content: Text('¿Deseas descargar el reporte de movimientos en formato CSV?\n\n'
                   'Período: ${_fechaInicio!.day}/${_fechaInicio!.month}/${_fechaInicio!.year} '
                   'a ${_fechaFin!.day}/${_fechaFin!.month}/${_fechaFin!.year}'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            
            final snackBar = SnackBar(
              content: Row(
                children: [
                  CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                  SizedBox(width: 16),
                  Text('Descargando movimientos...'),
                ],
              ),
              backgroundColor: Color(0xFF2E7D32),
              duration: Duration(minutes: 1),
            );
            
            ScaffoldMessenger.of(context).showSnackBar(snackBar);
            
            try {
              await DownloadService.downloadMovimientos(
                agenciaId: agenciaGlobal!.id,
                fechaInicio: _fechaInicio!.toIso8601String().split('T')[0],
                fechaFin: _fechaFin!.toIso8601String().split('T')[0],
                onSuccess: (message) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ Descarga iniciada'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                onError: (error) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ $error'),
                      backgroundColor: Colors.red,
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
              );
            } catch (e) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF2E7D32),
          ),
          child: Text('Descargar'),
        ),
      ],
    ),
  );
}

Future<void> _descargarReporteDepartamentos() async {
  if (agenciaGlobal == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Debes seleccionar una agencia primero'),
        backgroundColor: Colors.orange[800],
      ),
    );
    return;
  }

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Descargar Reporte'),
      content: Text('¿Deseas descargar el reporte de departamentos en formato CSV?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            
            final snackBar = SnackBar(
              content: Row(
                children: [
                  CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                  SizedBox(width: 16),
                  Text('Descargando departamentos...'),
                ],
              ),
              backgroundColor: Color(0xFF2E7D32),
              duration: Duration(minutes: 1),
            );
            
            ScaffoldMessenger.of(context).showSnackBar(snackBar);
            
            try {
              await DownloadService.downloadDepartamentos(
                agenciaId: agenciaGlobal!.id,
                onSuccess: (message) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ Descarga iniciada'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                onError: (error) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ $error'),
                      backgroundColor: Colors.red,
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
              );
            } catch (e) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF2E7D32),
          ),
          child: Text('Descargar'),
        ),
      ],
    ),
  );
}

  Future<void> _cargarReportes() async {
    if (agenciaGlobal == null) return;
    
    setState(() {
      _loadingInventario = true;
      _loadingMovimientos = true;
      _loadingDepartamentos = true;
    });

    try {
      // Cargar reporte de inventario
      final inventario = await ApiService.getReporteInventario(
        agenciaId: agenciaGlobal!.id,
      );
      
      // Cargar reporte de movimientos (últimos 30 días por defecto)
      final fechaFin = DateTime.now();
      final fechaInicio = fechaFin.subtract(Duration(days: 30));
      
      final movimientos = await ApiService.getReporteMovimientos(
        agenciaId: agenciaGlobal!.id,
        fechaInicio: fechaInicio.toIso8601String().split('T')[0],
        fechaFin: fechaFin.toIso8601String().split('T')[0],
      );
      
      // Cargar reporte de departamentos
      final departamentos = await ApiService.getReporteDepartamentos(
        agenciaId: agenciaGlobal!.id,
      );

      setState(() {
        _reporteInventario = inventario;
        _reporteMovimientos = movimientos;
        _reporteDepartamentos = departamentos;
        _fechaInicio = fechaInicio;
        _fechaFin = fechaFin;
      });
    } catch (e) {
      print('Error cargando reportes: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar reportes: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _loadingInventario = false;
        _loadingMovimientos = false;
        _loadingDepartamentos = false;
      });
    }
  }

  Future<void> _seleccionarFecha(BuildContext context, bool esInicio) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: esInicio ? _fechaInicio ?? DateTime.now().subtract(Duration(days: 30)) : _fechaFin ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    
    if (picked != null) {
      setState(() {
        if (esInicio) {
          _fechaInicio = picked;
        } else {
          _fechaFin = picked;
        }
      });
      
      // Recargar reporte de movimientos con las nuevas fechas
      await _cargarReporteMovimientosConFechas();
    }
  }

  Future<void> _cargarReporteMovimientosConFechas() async {
    if (agenciaGlobal == null || _fechaInicio == null || _fechaFin == null) return;
    
    setState(() {
      _loadingMovimientos = true;
    });

    try {
      final movimientos = await ApiService.getReporteMovimientos(
        agenciaId: agenciaGlobal!.id,
        fechaInicio: _fechaInicio!.toIso8601String().split('T')[0],
        fechaFin: _fechaFin!.toIso8601String().split('T')[0],
      );
      
      setState(() {
        _reporteMovimientos = movimientos;
      });
    } catch (e) {
      print('Error cargando movimientos: $e');
    } finally {
      setState(() {
        _loadingMovimientos = false;
      });
    }
  }

  Widget _buildTabInventario() {
    if (_loadingInventario) {
      return Center(child: CircularProgressIndicator());
    }
    
    if (_reporteInventario == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.grey[300]),
            SizedBox(height: 20),
            Text(
              'No hay datos de inventario',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    final stats = _reporteInventario!.estadisticas;
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tarjetas de estadísticas
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Productos',
                  '${stats.totalProductos}',
                  Icons.inventory,
                  Colors.blue,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Stock Total',
                  '${stats.totalStock}',
                  Icons.stacked_bar_chart,
                  Colors.green,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Bajo Stock',
                  '${stats.productosBajoStock}',
                  Icons.warning,
                  Colors.orange,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  '% Bajo Stock',
                  '${stats.porcentajeBajoStock}%',
                  Icons.percent,
                  Colors.red,
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          
          // Lista de productos
          Text(
            'Productos por Nivel de Stock',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          
          // Productos con stock BAJO
          if (_reporteInventario!.productos.any((p) => p.nivelStock == 'BAJO')) ...[
            _buildProductosSection('⚠️ Stock Bajo (<10)', Colors.red, 'BAJO'),
            SizedBox(height: 16),
          ],
          
          // Productos con stock MEDIO
          if (_reporteInventario!.productos.any((p) => p.nivelStock == 'MEDIO')) ...[
            _buildProductosSection('📊 Stock Medio (10-50)', Colors.orange, 'MEDIO'),
            SizedBox(height: 16),
          ],
          
          // Productos con stock ALTO
          if (_reporteInventario!.productos.any((p) => p.nivelStock == 'ALTO')) ...[
            _buildProductosSection('✅ Stock Alto (>50)', Colors.green, 'ALTO'),
          ],
        ],
      ),
    );
  }

  Widget _buildProductosSection(String title, Color color, String nivel) {
    final productos = _reporteInventario!.productos
        .where((p) => p.nivelStock == nivel)
        .toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.circle, size: 12, color: color),
              SizedBox(width: 8),
              Text(
                '$title (${productos.length})',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8),
        ...productos.map((producto) {
          return Card(
            margin: EdgeInsets.only(bottom: 8),
            child: ListTile(
              contentPadding: EdgeInsets.all(12),
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    producto.codigo,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ),
              title: Text(producto.nombre),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 4),
                  Text('Stock: ${producto.stock}'),
                  if (producto.ultimoMovimiento != null)
                    Text(
                      'Último movimiento: ${DateTime.parse(producto.ultimoMovimiento!).toLocal().toString().split(' ')[0]}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                ],
              ),
              trailing: Chip(
                label: Text('${producto.totalMovimientos} movimientos'),
                backgroundColor: Colors.grey[100],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildTabMovimientos() {
    if (_loadingMovimientos) {
      return Center(child: CircularProgressIndicator());
    }
    
    if (_reporteMovimientos == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.compare_arrows, size: 60, color: Colors.grey[300]),
            SizedBox(height: 20),
            Text(
              'No hay datos de movimientos',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    final stats = _reporteMovimientos!.estadisticas;
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selector de fechas
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rango de Fechas',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _seleccionarFecha(context, true),
                          child: Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.calendar_today, size: 20, color: Colors.grey[600]),
                                SizedBox(width: 8),
                                Text(
                                  _fechaInicio != null
                                      ? '${_fechaInicio!.day}/${_fechaInicio!.month}/${_fechaInicio!.year}'
                                      : 'Fecha inicio',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Text('a', style: TextStyle(color: Colors.grey[600])),
                      SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () => _seleccionarFecha(context, false),
                          child: Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.calendar_today, size: 20, color: Colors.grey[600]),
                                SizedBox(width: 8),
                                Text(
                                  _fechaFin != null
                                      ? '${_fechaFin!.day}/${_fechaFin!.month}/${_fechaFin!.year}'
                                      : 'Fecha fin',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          
          // Estadísticas
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Movimientos',
                  '${stats.totalMovimientos}',
                  Icons.swap_vert,
                  Colors.purple,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Entradas',
                  '${stats.totalEntradas}',
                  Icons.arrow_downward,
                  Colors.green,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Salidas',
                  '${stats.totalSalidas}',
                  Icons.arrow_upward,
                  Colors.red,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Balance',
                  '${stats.balance}',
                  Icons.balance,
                  Colors.blue,
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          
          // Lista de movimientos recientes
          Text(
            'Movimientos Recientes',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          
          ..._reporteMovimientos!.movimientos.take(10).map((movimiento) {
            return Card(
              margin: EdgeInsets.only(bottom: 8),
              child: ListTile(
                contentPadding: EdgeInsets.all(12),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: movimiento.tipo == 'ENTRADA'
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    movimiento.tipo == 'ENTRADA' ? Icons.arrow_downward : Icons.arrow_upward,
                    color: movimiento.tipo == 'ENTRADA' ? Colors.green : Colors.red,
                  ),
                ),
                title: Text(movimiento.productoNombre),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 4),
                    Text('Cantidad: ${movimiento.cantidad}'),
                    Text(
                      movimiento.tipo == 'ENTRADA'
                          ? 'Recibido por: ${movimiento.registradoPor}'
                          : 'Entregado a: ${movimiento.entregadoA}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      movimiento.fecha.toLocal().toString().split(' ')[0],
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    SizedBox(height: 4),
                    Text(
                      movimiento.fecha.toLocal().toString().split(' ')[1].substring(0, 5),
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildTabDepartamentos() {
    if (_loadingDepartamentos) {
      return Center(child: CircularProgressIndicator());
    }
    
    if (_reporteDepartamentos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.business, size: 60, color: Colors.grey[300]),
            SizedBox(height: 20),
            Text(
              'No hay datos de departamentos',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    final totalSalidas = _reporteDepartamentos.fold(0, (sum, depto) => sum + depto.totalSalidas);
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Estadística general
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Total de Salidas a Departamentos',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '$totalSalidas unidades',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${_reporteDepartamentos.length} departamentos',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          
          // Lista de departamentos
          Text(
            'Consumo por Departamento',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          
          ..._reporteDepartamentos.map((depto) {
            final porcentaje = totalSalidas > 0 ? (depto.totalSalidas / totalSalidas * 100) : 0;
            
            return Card(
              margin: EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: EdgeInsets.all(16),
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Center(
                    child: Text(
                      depto.departamento.substring(0, 2),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ),
                title: Text(depto.departamento),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: porcentaje / 100,
                            backgroundColor: Colors.grey[200],
                            color: Colors.blue,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          '${porcentaje.toStringAsFixed(1)}%',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${depto.totalSalidas} unidades',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${depto.totalMovimientos} movimientos',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 24, color: color),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('Reportes', style: TextStyle(fontSize: 18)),
            if (agenciaGlobal != null)
              Text(
                agenciaGlobal!.nombre,
                style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.8)),
              ),
          ],
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: Icon(Icons.inventory), text: 'Inventario'),
            Tab(icon: Icon(Icons.compare_arrows), text: 'Movimientos'),
            Tab(icon: Icon(Icons.business), text: 'Departamentos'),
          ],
        ),
        actions: [
          // Botón de descarga según la pestaña activa
          IconButton(
            icon: Icon(Icons.download),
            onPressed: () {
              switch (_tabController.index) {
                case 0: // Inventario
                  _descargarReporteInventario();
                  break;
                case 1: // Movimientos
                  _descargarReporteMovimientos();
                  break;
                case 2: // Departamentos
                  _descargarReporteDepartamentos();
                  break;
              }
            },
            tooltip: 'Descargar reporte',
          ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _cargarReportes,
            tooltip: 'Actualizar reportes',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTabInventario(),
          _buildTabMovimientos(),
          _buildTabDepartamentos(),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}