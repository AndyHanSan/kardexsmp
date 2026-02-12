import 'package:flutter/material.dart';
import 'package:kardexsmp/main.dart';
import 'package:kardexsmp/models/producto.dart';
import 'package:kardexsmp/models/agencia.dart';
import 'package:kardexsmp/models/traslado.dart';
import 'package:kardexsmp/services/api_service.dart';

class TrasladosScreen extends StatefulWidget {
  @override
  _TrasladosScreenState createState() => _TrasladosScreenState();
}

class _TrasladosScreenState extends State<TrasladosScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  List<Producto> productos = [];
  List<Agencia> agencias = [];
  List<Traslado> traslados = [];
  
  bool _loadingProductos = false;
  bool _loadingAgencias = false;
  bool _loadingTraslados = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _cargarDatosIniciales();
  }

  Future<void> _cargarDatosIniciales() async {
    await Future.wait([
      _cargarProductos(),
      _cargarAgencias(),
      _cargarTraslados(),
    ]);
  }

  Future<void> _cargarProductos() async {
    if (agenciaGlobal == null) return;
    setState(() => _loadingProductos = true);
    try {
      productos = await ApiService.getProductos(agenciaId: agenciaGlobal!.id);
    } catch (e) {
      print('Error cargando productos: $e');
    } finally {
      setState(() => _loadingProductos = false);
    }
  }

  Future<void> _cargarAgencias() async {
    setState(() => _loadingAgencias = true);
    try {
      agencias = await ApiService.getAgencias();
    } catch (e) {
      print('Error cargando agencias: $e');
    } finally {
      setState(() => _loadingAgencias = false);
    }
  }

  Future<void> _cargarTraslados() async {
    if (agenciaGlobal == null) return;
    setState(() => _loadingTraslados = true);
    try {
      traslados = await ApiService.getTraslados(agenciaId: agenciaGlobal!.id);
    } catch (e) {
      print('Error cargando traslados: $e');
    } finally {
      setState(() => _loadingTraslados = false);
    }
  }

  void _nuevoTraslado() {
    if (agenciaGlobal == null) {
      _mostrarError('Selecciona una agencia primero');
      return;
    }

    if (productos.isEmpty) {
      _mostrarError('No hay productos disponibles en esta agencia');
      return;
    }

    if (agencias.length < 2) {
      _mostrarError('Se necesitan al menos 2 agencias para realizar traslados');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => _TrasladoDialog(
        productos: productos,
        agencias: agencias.where((a) => a.id != agenciaGlobal!.id).toList(),
        agenciaOrigen: agenciaGlobal!,
        onSuccess: () {
          _cargarTraslados();
          _cargarProductos(); // Recargar stock actualizado
        },
      ),
    );
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('Traslados', style: TextStyle(fontSize: 18)),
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
            Tab(icon: Icon(Icons.compare_arrows), text: 'Nuevo Traslado'),
            Tab(icon: Icon(Icons.history), text: 'Historial'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _cargarDatosIniciales,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNuevoTraslado(),
          _buildHistorialTraslados(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _nuevoTraslado,
        backgroundColor: Color(0xFF2E7D32),
        child: Icon(Icons.add),
        tooltip: 'Nuevo Traslado',
      ),
    );
  }

  Widget _buildNuevoTraslado() {
    if (_loadingProductos || _loadingAgencias) {
      return Center(child: CircularProgressIndicator());
    }

    if (agenciaGlobal == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.store, size: 60, color: Colors.grey[300]),
            SizedBox(height: 20),
            Text('Selecciona una agencia primero'),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/seleccion-agencia'),
              child: Text('Seleccionar Agencia'),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.compare_arrows, size: 80, color: Color(0xFF2E7D32).withOpacity(0.5)),
          SizedBox(height: 20),
          Text(
            'Presiona el botón + para',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          Text(
            'realizar un nuevo traslado',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorialTraslados() {
    if (_loadingTraslados) {
      return Center(child: CircularProgressIndicator());
    }

    if (traslados.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 60, color: Colors.grey[300]),
            SizedBox(height: 20),
            Text('No hay traslados registrados'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: traslados.length,
      itemBuilder: (context, index) {
        final t = traslados[index];
        return Card(
          margin: EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.swap_horiz, color: Colors.blue),
            ),
            title: Text(
              t.productoNombre,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text('Código: ${t.codigoProducto}'),
                Row(
                  children: [
                    Icon(Icons.arrow_forward, size: 14, color: Colors.grey[600]),
                    SizedBox(width: 4),
                    Text('${t.agenciaOrigen} → ${t.agenciaDestino}'),
                  ],
                ),
                if (t.observaciones != null && t.observaciones!.isNotEmpty)
                  Text('Obs: ${t.observaciones}', style: TextStyle(fontSize: 12)),
                SizedBox(height: 4),
                Text(
                  '${t.fecha.toLocal().toString().split(' ')[0]} - ${t.registradoPor}',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
            trailing: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${t.cantidad}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================
// DIÁLOGO PARA NUEVO TRASLADO
// ============================================
class _TrasladoDialog extends StatefulWidget {
  final List<Producto> productos;
  final List<Agencia> agencias;
  final Agencia agenciaOrigen;
  final VoidCallback onSuccess;

  const _TrasladoDialog({
    required this.productos,
    required this.agencias,
    required this.agenciaOrigen,
    required this.onSuccess,
  });

  @override
  __TrasladoDialogState createState() => __TrasladoDialogState();
}

class __TrasladoDialogState extends State<_TrasladoDialog> {
  Producto? _productoSeleccionado;
  Agencia? _agenciaDestinoSeleccionada;
  final _cantidadCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  bool _cargando = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.swap_horiz, color: Colors.blue, size: 28),
            SizedBox(width: 12),
            Text(
              'Nuevo Traslado',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Agencia Origen (solo lectura)
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.store, color: Colors.blue, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Agencia Origen', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                        Text(
                          widget.agenciaOrigen.nombre,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            
            // Selector de Producto
            Text('Producto', style: TextStyle(fontWeight: FontWeight.w500)),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: DropdownButton<Producto>(
                value: _productoSeleccionado,
                isExpanded: true,
                underline: SizedBox(),
                hint: Text('Selecciona un producto'),
                items: widget.productos.map((p) {
                  return DropdownMenuItem(
                    value: p,
                    child: Text('${p.nombre} (Stock: ${p.stock})'),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _productoSeleccionado = value),
              ),
            ),
            SizedBox(height: 16),
            
            // Selector de Agencia Destino
            Text('Agencia Destino', style: TextStyle(fontWeight: FontWeight.w500)),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: DropdownButton<Agencia>(
                value: _agenciaDestinoSeleccionada,
                isExpanded: true,
                underline: SizedBox(),
                hint: Text('Selecciona agencia destino'),
                items: widget.agencias.map((a) {
                  return DropdownMenuItem(
                    value: a,
                    child: Text(a.nombre),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _agenciaDestinoSeleccionada = value),
              ),
            ),
            SizedBox(height: 16),
            
            // Cantidad
            TextField(
              controller: _cantidadCtrl,
              decoration: InputDecoration(
                labelText: 'Cantidad',
                prefixIcon: Icon(Icons.numbers),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16),
            
            // Observaciones
            TextField(
              controller: _obsCtrl,
              decoration: InputDecoration(
                labelText: 'Observaciones (opcional)',
                prefixIcon: Icon(Icons.note_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _cargando ? null : () => Navigator.pop(context),
          child: Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _cargando ? null : _realizarTraslado,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
          child: _cargando
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Text('Realizar Traslado'),
        ),
      ],
    );
  }

  Future<void> _realizarTraslado() async {
    // Validaciones
    if (_productoSeleccionado == null) {
      _mostrarError('Selecciona un producto');
      return;
    }

    if (_agenciaDestinoSeleccionada == null) {
      _mostrarError('Selecciona agencia destino');
      return;
    }

    final cantidad = int.tryParse(_cantidadCtrl.text) ?? 0;
    if (cantidad <= 0) {
      _mostrarError('La cantidad debe ser mayor a 0');
      return;
    }

    if (cantidad > _productoSeleccionado!.stock) {
      _mostrarError('Stock insuficiente. Disponible: ${_productoSeleccionado!.stock}');
      return;
    }

    setState(() => _cargando = true);

    try {
      await ApiService.registrarTraslado(
        productoId: _productoSeleccionado!.id,
        agenciaOrigenId: widget.agenciaOrigen.id,
        agenciaDestinoId: _agenciaDestinoSeleccionada!.id,
        cantidad: cantidad,
        registradoPor: ApiService.usuarioSesion,
        observaciones: _obsCtrl.text.trim(),
      );

      Navigator.pop(context);
      widget.onSuccess();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Traslado realizado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _mostrarError('Error al realizar traslado: $e');
    } finally {
      setState(() => _cargando = false);
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
      ),
    );
  }
}