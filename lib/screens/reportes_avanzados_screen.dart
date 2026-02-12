import 'package:flutter/material.dart';
import 'package:kardexsmp/services/api_service.dart';
import 'package:kardexsmp/models/reporte_avanzado.dart';
import 'package:kardexsmp/main.dart';
import '../widgets/selector_fechas.dart';

class ReportesAvanzadosScreen extends StatefulWidget {
  @override
  _ReportesAvanzadosScreenState createState() => _ReportesAvanzadosScreenState();
}

class _ReportesAvanzadosScreenState extends State<ReportesAvanzadosScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Datos
  StockValorizado? _stockValorizado;
  ReporteRotacion? _reporteRotacion;
  TendenciaMensual? _tendenciaMensual;
  List<TopProducto> _topProductos = [];
  List<ComparativoAgencia> _comparativoAgencias = [];
  // En la sección de variables de estado, agrega:
  ReporteTraslados? _reporteTraslados;
  bool _loadingTraslados = false;
  
  // Estados de carga
  bool _loadingStock = false;
  bool _loadingRotacion = false;
  bool _loadingTendencia = false;
  bool _loadingTop = false;
  bool _loadingComparativo = false;
  // Variables de fecha para cada reporte
  DateTime? _fechaCorteValorizado;
  DateTime? _fechaInicioRotacion;
  DateTime? _fechaFinRotacion;
  DateTime? _fechaInicioTop;
  DateTime? _fechaFinTop;
  DateTime? _fechaInicioComparativo;
  DateTime? _fechaFinComparativo;
  DateTime? _fechaInicioTraslados;
  DateTime? _fechaFinTraslados;
  // Filtros
  String _topTipo = 'salidas';
  DateTime? _fechaInicio;
  DateTime? _fechaFin;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _cargarTodosLosReportes();
  }

  Future<void> _cargarTodosLosReportes() async {
    if (agenciaGlobal == null) return;
    
    await Future.wait([
      _cargarStockValorizado(),
      _cargarRotacion(),
      _cargarTendencia(),
      _cargarTopProductos(),
      _cargarComparativoAgencias(),
      _cargarReporteTraslados(),
    ]);
  }

// Traslados con fechas
  Future<void> _cargarReporteTraslados() async {
    if (agenciaGlobal == null) return;
    
    setState(() => _loadingTraslados = true);
    try {
      _reporteTraslados = await ApiService.getReporteTraslados(
        agenciaId: agenciaGlobal!.id,
        fechaInicio: _fechaInicioTraslados?.toIso8601String().split('T')[0],
        fechaFin: _fechaFinTraslados?.toIso8601String().split('T')[0],
      );
    } catch (e) {
      print('Error reporte traslados: $e');
    } finally {
      setState(() => _loadingTraslados = false);
    }
  }

// Stock Valorizado con fecha de corte
  Future<void> _cargarStockValorizado() async {
    if (agenciaGlobal == null) return;
    
    setState(() => _loadingStock = true);
    try {
      _stockValorizado = await ApiService.getStockValorizado(
        agenciaId: agenciaGlobal!.id,
        fechaCorte: _fechaCorteValorizado?.toIso8601String().split('T')[0],
      );
    } catch (e) {
      print('Error stock valorizado: $e');
    } finally {
      setState(() => _loadingStock = false);
    }
  }

// Rotación con fechas
  Future<void> _cargarRotacion() async {
    if (agenciaGlobal == null) return;
    
    setState(() => _loadingRotacion = true);
    try {
      _reporteRotacion = await ApiService.getReporteRotacion(
        agenciaId: agenciaGlobal!.id,
        fechaInicio: _fechaInicioRotacion?.toIso8601String().split('T')[0],
        fechaFin: _fechaFinRotacion?.toIso8601String().split('T')[0],
      );
    } catch (e) {
      print('Error rotación: $e');
    } finally {
      setState(() => _loadingRotacion = false);
    }
  }

  Future<void> _cargarTendencia() async {
    setState(() => _loadingTendencia = true);
    try {
      _tendenciaMensual = await ApiService.getTendenciaMensual(
        agenciaId: agenciaGlobal!.id,
        meses: 12,
      );
    } catch (e) {
      print('Error tendencia: $e');
    } finally {
      setState(() => _loadingTendencia = false);
    }
  }
// Top 10 con fechas
  Future<void> _cargarTopProductos() async {
    if (agenciaGlobal == null) return;
    
    setState(() => _loadingTop = true);
    try {
      _topProductos = await ApiService.getTopProductos(
        agenciaId: agenciaGlobal!.id,
        tipo: _topTipo,
        fechaInicio: _fechaInicioTop?.toIso8601String().split('T')[0],
        fechaFin: _fechaFinTop?.toIso8601String().split('T')[0],
      );
    } catch (e) {
      print('Error top productos: $e');
    } finally {
      setState(() => _loadingTop = false);
    }
  }

// Comparativo Agencias con fechas
  Future<void> _cargarComparativoAgencias() async {
    setState(() => _loadingComparativo = true);
    try {
      _comparativoAgencias = await ApiService.getComparativoAgencias(
        fechaInicio: _fechaInicioComparativo?.toIso8601String().split('T')[0],
        fechaFin: _fechaFinComparativo?.toIso8601String().split('T')[0],
      );
    } catch (e) {
      print('Error comparativo: $e');
    } finally {
      setState(() => _loadingComparativo = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('Reportes Avanzados', style: TextStyle(fontSize: 18)),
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
          isScrollable: true,
          tabs: [
            Tab(icon: Icon(Icons.attach_money), text: 'Valorizado'),
            Tab(icon: Icon(Icons.autorenew), text: 'Rotación'),
            Tab(icon: Icon(Icons.show_chart), text: 'Tendencia'),
            Tab(icon: Icon(Icons.star), text: 'Top 10'),
            Tab(icon: Icon(Icons.compare_arrows), text: 'Agencias'),
            Tab(icon: Icon(Icons.swap_horiz), text: 'Traslados'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _cargarTodosLosReportes,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildStockValorizado(),
          _buildRotacion(),
          _buildTendencia(),
          _buildTopProductos(),
          _buildComparativoAgencias(),
          _buildReporteTraslados(),
        ],
      ),
    );
  }

  // ========== TAB 1: STOCK VALORIZADO ==========
  Widget _buildStockValorizado() {
    if (_loadingStock) return Center(child: CircularProgressIndicator());
    if (_stockValorizado == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory, size: 60, color: Colors.grey[300]),
            SizedBox(height: 20),
            Text('No hay datos de stock valorizado'),
          ],
        ),
      );
    }

    final stats = _stockValorizado!.estadisticas;
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tarjetas de estadísticas
          Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'VALOR TOTAL DEL INVENTARIO',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '\$${stats.valorTotalInventario.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildValorizadoMetric(
                        'Productos',
                        '${stats.totalProductos}',
                        Icons.inventory,
                        Colors.blue,
                      ),
                      _buildValorizadoMetric(
                        'Stock Total',
                        '${stats.stockTotal}',
                        Icons.storage,
                        Colors.green,
                      ),
                      _buildValorizadoMetric(
                        'Promedio',
                        '\$${stats.promedioValorProducto.toStringAsFixed(2)}',
                        Icons.attach_money,
                        Colors.orange,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          // Selector de fecha de corte
          SizedBox(
            width: double.infinity,
            child: SelectorFechas(
              mostrarFechaCorte: true,
              fechaCorte: _fechaCorteValorizado,
              onFechaCorteCambiada: (fecha) {
                setState(() => _fechaCorteValorizado = fecha);
                _cargarStockValorizado();
              },
              onFechasCambiadas: (inicio, fin) {},
            ),
          ),
SizedBox(height: 20),
          Text(
            'Detalle de Productos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          
          // Lista de productos valorizados
          ..._stockValorizado!.productos.map((producto) {
            return Card(
              margin: EdgeInsets.only(bottom: 8),
              child: ListTile(
                contentPadding: EdgeInsets.all(12),
                title: Text(
                  producto.nombre,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 4),
                    Text('Código: ${producto.codigo}'),
                    Text('Agencia: ${producto.agenciaNombre}'),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${producto.valorTotal.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${producto.stock} unds × \$${producto.precio.toStringAsFixed(2)}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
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

  Widget _buildValorizadoMetric(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
      ],
    );
  }

  // ========== TAB 2: ROTACIÓN ==========
  Widget _buildRotacion() {
    if (_loadingRotacion) return Center(child: CircularProgressIndicator());
    if (_reporteRotacion == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.autorenew, size: 60, color: Colors.grey[300]),
            SizedBox(height: 20),
            Text('No hay datos de rotación'),
          ],
        ),
      );
    }

    final stats = _reporteRotacion!.estadisticas;
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selector de fechas (simplificado)
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Rotación Promedio',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${(stats.rotacionPromedio * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: _getRotacionColor(stats.rotacionPromedio),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${stats.totalProductos} productos evaluados',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: SelectorFechas(
              fechaInicio: _fechaInicioRotacion,
              fechaFin: _fechaFinRotacion,
              onFechasCambiadas: (inicio, fin) {
                setState(() {
                  _fechaInicioRotacion = inicio;
                  _fechaFinRotacion = fin;
                });
                _cargarRotacion();
              },
            ),
          ),
          
          Text(
            'Productos por Nivel de Rotación',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          
          // ALTA rotación
          ..._buildRotacionSection('ALTA', Colors.green, 0.7, 1.0),
          // MEDIA rotación
          ..._buildRotacionSection('MEDIA', Colors.blue, 0.4, 0.69),
          // BAJA rotación
          ..._buildRotacionSection('BAJA', Colors.orange, 0.1, 0.39),
          // SIN movimiento
          ..._buildRotacionSection('SIN MOVIMIENTO', Colors.red, 0, 0.09),
        ],
      ),
    );
  }

  List<Widget> _buildRotacionSection(String titulo, Color color, double min, double max) {
    final productos = _reporteRotacion!.productos
        .where((p) => p.rotacion >= min && p.rotacion <= max)
        .toList();
    
    if (productos.isEmpty) return [];
    
    return [
      Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        margin: EdgeInsets.only(bottom: 8),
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
              '$titulo (${productos.length})',
              style: TextStyle(fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
      ...productos.map((p) {
        return Card(
          margin: EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(p.nombre),
            subtitle: Text('${p.agenciaNombre} · Stock: ${p.stockActual}'),
            trailing: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${(p.rotacion * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
        );
      }).toList(),
      SizedBox(height: 8),
    ];
  }

  Color _getRotacionColor(double rotacion) {
    if (rotacion >= 0.7) return Colors.green;
    if (rotacion >= 0.4) return Colors.blue;
    if (rotacion >= 0.1) return Colors.orange;
    return Colors.red;
  }

  // ========== TAB 3: TENDENCIA MENSUAL ==========
  Widget _buildTendencia() {
    if (_loadingTendencia) return Center(child: CircularProgressIndicator());
    if (_tendenciaMensual == null) {
      return Center(child: Text('No hay datos de tendencia'));
    }

    final tendencia = _tendenciaMensual!;
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildTendenciaMetric(
                        'Entradas',
                        '${tendencia.totalEntradas}',
                        Colors.green,
                      ),
                      _buildTendenciaMetric(
                        'Salidas',
                        '${tendencia.totalSalidas}',
                        Colors.red,
                      ),
                      _buildTendenciaMetric(
                        'Balance',
                        '${tendencia.balanceTotal}',
                        tendencia.balanceTotal >= 0 ? Colors.blue : Colors.orange,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          
          Text(
            'Evolución Mensual',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          
          // Lista de meses
          ...tendencia.tendencia.map((mes) {
            return Card(
              margin: EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      mes.mes.split('-')[1],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                title: Text(mes.mesFormateado),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 4),
                    Text('Entradas: ${mes.entradas} · Salidas: ${mes.salidas}'),
                  ],
                ),
                trailing: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: mes.balance >= 0 
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${mes.balance >= 0 ? "+" : ""}${mes.balance}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: mes.balance >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildTendenciaMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
        ),
        SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }

  // ========== TAB 4: TOP PRODUCTOS ==========
Widget _buildTopProductos() {
  return Column(
    children: [
      // Selector de fechas
      Padding(
        padding: const EdgeInsets.all(16),
        child: SelectorFechas(
          fechaInicio: _fechaInicioTop,
          fechaFin: _fechaFinTop,
          onFechasCambiadas: (inicio, fin) {
            setState(() {
              _fechaInicioTop = inicio;
              _fechaFinTop = fin;
            });
            _cargarTopProductos();
          },
        ),
      ),
      
      // Selector de tipo
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Text('Ordenar por: ', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            Expanded(
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'salidas', 
                    label: Text('Salidas'), 
                    icon: Icon(Icons.arrow_upward)
                  ),
                  ButtonSegment(
                    value: 'entradas', 
                    label: Text('Entradas'), 
                    icon: Icon(Icons.arrow_downward)
                  ),
                  ButtonSegment(
                    value: 'rotacion', 
                    label: Text('Rotación'), 
                    icon: Icon(Icons.autorenew)
                  ),
                ],
                selected: {_topTipo},
                onSelectionChanged: (Set<String> selected) {
                  setState(() {
                    _topTipo = selected.first;
                  });
                  _cargarTopProductos();
                },
              ),
            ),
          ],
        ),
      ),
      
      const SizedBox(height: 16),
      
      // ✅ CORREGIDO: Expanded con Container padre con altura fija
      Expanded(
        child: _loadingTop
            ? const Center(child: CircularProgressIndicator())
            : _topProductos.isEmpty
                ? const Center(child: Text('No hay datos'))
                : Container(
                    constraints: const BoxConstraints(maxWidth: double.infinity),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _topProductos.length,
                      itemBuilder: (context, index) {
                        final producto = _topProductos[index];
                        final puesto = index + 1;
                        
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: puesto <= 3 
                                    ? Colors.amber.withOpacity(0.2)
                                    : Colors.grey[100],
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '$puesto',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: puesto <= 3 ? Colors.amber[800] : Colors.grey[600],
                                  ),
                                ),
                              ),
                            ),
                            title: Text(
                              producto.nombre,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${producto.agenciaNombre} · Stock: ${producto.stockActual}',
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${producto.indicador}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _topTipo == 'salidas' 
                                      ? 'salidas' 
                                      : (_topTipo == 'entradas' ? 'entradas' : 'rotación'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
      ),
    ],
  );
}

  // ========== TAB 5: COMPARATIVO AGENCIAS ==========
  Widget _buildComparativoAgencias() {
    if (_loadingComparativo) return Center(child: CircularProgressIndicator());
    if (_comparativoAgencias.isEmpty) {
      return Center(child: Text('No hay datos de agencias'));
    }

    final totalValor = _comparativoAgencias.fold(0.0, (sum, a) => sum + a.valorInventario);
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
          width: double.infinity,
            child:SelectorFechas(
              fechaInicio: _fechaInicioComparativo,
              fechaFin: _fechaFinComparativo,
              onFechasCambiadas: (inicio, fin) {
                _fechaInicioComparativo = inicio;
                _fechaFinComparativo = fin;
                _cargarComparativoAgencias();
              },
            ),
          ),
          SizedBox(height: 20),
          Text(
            'Ranking de Agencias',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          
          ..._comparativoAgencias.map((agencia) {
            return Card(
              margin: EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(0xFF2E7D32).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              agencia.nombre.substring(0, 1),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                agencia.nombre,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '${agencia.totalProductos} productos · ${agencia.stockTotal} unidades',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${agencia.porcentajeDelTotal.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: agencia.valorInventario / totalValor,
                      backgroundColor: Colors.grey[200],
                      color: Color(0xFF2E7D32),
                      minHeight: 8,
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Valor: \$${agencia.valorInventario.toStringAsFixed(2)}',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Movimientos: ${agencia.totalMovimientos}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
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

  // ========== TAB 6: REPORTE DE TRASLADOS ==========
  Widget _buildReporteTraslados() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // ============================================
          // 1. SELECTOR DE FECHAS (SIEMPRE VISIBLE)
          // ============================================
          SizedBox(
          width: double.infinity,
            child:SelectorFechas(
              fechaInicio: _fechaInicioTraslados,
              fechaFin: _fechaFinTraslados,
              onFechasCambiadas: (inicio, fin) {
                _fechaInicioTraslados = inicio;
                _fechaFinTraslados = fin;
                _cargarReporteTraslados();  // Recargar con filtros
              },
            ),
          ),
          SizedBox(height: 20),
          
          // ============================================
          // 2. ESTADO DE CARGA
          // ============================================
          if (_loadingTraslados)
            const Center(child: CircularProgressIndicator())
          
          // ============================================
          // 3. SIN DATOS
          // ============================================
          else if (_reporteTraslados == null)
            Center(
              child: Column(
                children: [
                  Icon(Icons.swap_horiz, size: 60, color: Colors.grey[300]),
                  SizedBox(height: 20),
                  Text(
                    'No hay datos de traslados',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  if (_fechaInicioTraslados != null || _fechaFinTraslados != null)
                    Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Text(
                        'Intenta con un rango de fechas diferente',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                ],
              ),
            )
          
          // ============================================
          // 4. CONTENIDO COMPLETO
          // ============================================
          else
            _buildContenidoTraslados(),
        ],
      ),
    );
  }

  // ============================================
  // CONTENIDO DEL REPORTE DE TRASLADOS
  // ============================================
  Widget _buildContenidoTraslados() {
    final stats = _reporteTraslados!.estadisticas;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ------------------------------------------------------------
        // TARJETAS DE ESTADÍSTICAS
        // ------------------------------------------------------------
        Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                // Indicador de filtro activo
                if (_fechaInicioTraslados != null || _fechaFinTraslados != null)
                  Container(
                    margin: EdgeInsets.only(bottom: 16),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Mostrando: ${_fechaInicioTraslados != null ? '${_fechaInicioTraslados!.day}/${_fechaInicioTraslados!.month}/${_fechaInicioTraslados!.year}' : 'Inicio'} → '
                      '${_fechaFinTraslados != null ? '${_fechaFinTraslados!.day}/${_fechaFinTraslados!.month}/${_fechaFinTraslados!.year}' : 'Ahora'}',
                      style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                    ),
                  ),
                
                // Métricas
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildTrasladoMetric(
                      'Traslados',
                      '${stats.totalTraslados}',
                      Icons.compare_arrows,
                      Colors.blue,
                    ),
                    _buildTrasladoMetric(
                      'Unidades',
                      '${stats.totalUnidades}',
                      Icons.inventory,
                      Colors.green,
                    ),
                    _buildTrasladoMetric(
                      'Productos',
                      '${stats.productosTrasladados}',
                      Icons.category,
                      Colors.orange,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 24),
        
        // ------------------------------------------------------------
        // TOP 5 PRODUCTOS MÁS TRASLADADOS
        // ------------------------------------------------------------
        if (_reporteTraslados!.topProductos.isNotEmpty) ...[
        const Text(
          '📦 Top 10 Productos más trasladados',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ..._reporteTraslados!.topProductos.map((producto) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Producto y código
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            '${producto.vecesTrasladado}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              producto.nombre,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Código: ${producto.codigo}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Total unidades
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${producto.totalUnidades}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            Text(
                              'unidades',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // ✅ ORIGEN Y DESTINO (NUEVO)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        // Origen
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.output,
                                  size: 16,
                                  color: Colors.orange,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Origen',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                    Text(
                                      producto.agenciaOrigen,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Flecha
                        const Icon(
                          Icons.arrow_forward,
                          size: 20,
                          color: Colors.grey,
                        ),
                        
                        // Destino
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.input,
                                  size: 16,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Destino',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                    Text(
                                      producto.agenciaDestino,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Frecuencia
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.repeat,
                        size: 14,
                        color: Colors.grey[500],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${producto.vecesTrasladado} traslados realizados',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
        const SizedBox(height: 24),
      ],
              
        // ------------------------------------------------------------
        // TRASLADOS ENTRE AGENCIAS
        // ------------------------------------------------------------
        if (_reporteTraslados!.trasladosPorAgencia.isNotEmpty) ...[
          Text(
            '🔄 Traslados entre Agencias',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          ..._reporteTraslados!.trasladosPorAgencia.map((relacion) {
            return Card(
              margin: EdgeInsets.only(bottom: 8),
              child: ListTile(
                contentPadding: EdgeInsets.all(16),
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.swap_horiz, color: Colors.green, size: 28),
                ),
                title: Text(
                  '${relacion.agenciaOrigen} → ${relacion.agenciaDestino}',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${relacion.totalTraslados} traslados',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${relacion.totalUnidades} unidades',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
          SizedBox(height: 24),
        ],
        
        // ------------------------------------------------------------
        // TENDENCIA MENSUAL
        // ------------------------------------------------------------
        if (_reporteTraslados!.tendenciaMensual.isNotEmpty) ...[
          Text(
            '📈 Tendencia Mensual',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: _reporteTraslados!.tendenciaMensual.map((mes) {
                  final maxUnidades = _reporteTraslados!.tendenciaMensual
                      .map((m) => m.totalUnidades)
                      .reduce((a, b) => a > b ? a : b);
                  
                  return Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        Container(
                          width: 70,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mes.mesFormateado,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                '${mes.totalTraslados}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${mes.totalUnidades} unds',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    '${(mes.totalUnidades / maxUnidades * 100).toStringAsFixed(0)}%',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.blue[700],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              LinearProgressIndicator(
                                value: mes.totalUnidades / (maxUnidades + 1),
                                backgroundColor: Colors.grey[200],
                                color: Colors.blue,
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
        
        // ------------------------------------------------------------
        // MENSAJE SI NO HAY DATOS EN ALGUNA SECCIÓN
        // ------------------------------------------------------------
        if (_reporteTraslados!.topProductos.isEmpty && 
            _reporteTraslados!.trasladosPorAgencia.isEmpty && 
            _reporteTraslados!.tendenciaMensual.isEmpty) ...[
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(Icons.info_outline, size: 48, color: Colors.grey[400]),
                  SizedBox(height: 16),
                  Text(
                    'No hay suficientes datos para mostrar',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text(
                    'Realiza traslados para ver estadísticas',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ============================================
  // WIDGET PARA MÉTRICAS DE TRASLADOS
  // ============================================
  Widget _buildTrasladoMetric(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 28, color: color),
        ),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}