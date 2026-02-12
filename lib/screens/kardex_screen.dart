import 'package:flutter/material.dart';
import 'package:kardexsmp/main.dart';
import '../models/producto.dart';
import '../models/movimiento_kardex.dart';
import '../services/api_service.dart';
import '../models/agencia.dart';
import '../models/departamento.dart';

class KardexScreen extends StatefulWidget {
  final Agencia? agencia;
  
  const KardexScreen({Key? key, this.agencia}) : super(key: key);

  @override
  _KardexScreenState createState() => _KardexScreenState();
}

class _KardexScreenState extends State<KardexScreen> {
  List<Producto> productos = [];
  Producto? productoSeleccionado;
  Future<List<MovimientoKardex>>? movimientosFuture;
  String get usuarioSesion => ApiService.usuarioSesion.isNotEmpty 
    ? ApiService.usuarioSesion 
    : 'Usuario';

  @override
  void initState() {
    super.initState();
    _refrescarKardex();
  }

  void _navegarASeleccionAgencia() {
  Navigator.pushNamed(context, '/seleccion-agencia').then((_) {
    // Cuando regresa de seleccionar agencia, refrescar los datos
    _refrescarKardex();
  });
}


  void _refrescarKardex() async {
    try {
      // Filtrar movimientos por agencia global
      final nuevosMovimientos = await ApiService.getMovimientos(agenciaId: agenciaGlobal?.id);
      // Filtrar productos por agencia global
      final productosActualizados = await ApiService.getProductos(agenciaId: agenciaGlobal?.id);

      setState(() {
        movimientosFuture = Future.value(nuevosMovimientos);
        productos = productosActualizados;
        if (productos.isNotEmpty && (productoSeleccionado == null || !productos.contains(productoSeleccionado))) {
          productoSeleccionado = productos[0];
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al refrescar Kardex: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _registrarMovimiento(String tipo) async {
    if (agenciaGlobal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Debes seleccionar una agencia primero'),
          backgroundColor: Colors.orange[800],
        ),
      );
      return;
    }
    // Cargar departamentos solo para SALIDAS
    List<Departamento> departamentos = [];
    if (tipo == 'SALIDA') {
      try {
        departamentos = await ApiService.getDepartamentos();
        if (departamentos.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No hay departamentos disponibles'),
              backgroundColor: Colors.orange[800],
            ),
          );
          return;
        }
      } catch (e) {
        print('Error cargando departamentos: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar departamentos'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }
    
    showDialog(
      context: context,
      builder: (context) {
        final cantidadCtrl = TextEditingController();
        final obsCtrl = TextEditingController();
        Producto? productoDialog = productoSeleccionado;
        Departamento? departamentoSeleccionado = tipo == 'SALIDA' 
            ? departamentos.first
            : null;

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: tipo == 'ENTRADA' ? Colors.green[50] : Colors.red[50],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      tipo == 'ENTRADA' ? Icons.arrow_downward : Icons.arrow_upward,
                      color: tipo == 'ENTRADA' ? Colors.green : Colors.red,
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Registrar $tipo',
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
                    Text(
                      'Producto',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: DropdownButton<Producto>(
                        value: productoDialog,
                        isExpanded: true,
                        underline: SizedBox(),
                        items: productos
                            .where((p) => agenciaGlobal == null || p.agenciaId == agenciaGlobal!.id)
                            .map((p) => DropdownMenuItem(
                                  value: p,
                                  child: Text('${p.nombre} (Stock: ${p.stock})'),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setStateDialog(() {
                            productoDialog = value;
                          });
                        },
                        dropdownColor: Colors.white,
                        icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                        iconSize: 30,
                        elevation: 2,
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: cantidadCtrl,
                      decoration: InputDecoration(
                        labelText: 'Cantidad',
                        prefixIcon: Icon(Icons.numbers, color: Colors.grey[600]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Color(0xFF2E7D32)),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 16),
                    Text(
                      tipo == 'ENTRADA' ? 'Recibido por:' : 'Entregado a:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8),
                    if (tipo == 'ENTRADA')
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.person, color: Color(0xFF2E7D32), size: 20),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Usuario actual',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  Text(
                                    usuarioSesion,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[800],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: DropdownButton<Departamento>(
                          value: departamentoSeleccionado,
                          isExpanded: true,
                          underline: SizedBox(),
                          items: departamentos
                              .map((d) => DropdownMenuItem(
                                    value: d,
                                    child: Text(d.nombre),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setStateDialog(() {
                              departamentoSeleccionado = value;
                            });
                          },
                          dropdownColor: Colors.white,
                          icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                          iconSize: 30,
                          elevation: 2,
                        ),
                      ),
                    SizedBox(height: 16),
                    TextField(
                      controller: obsCtrl,
                      decoration: InputDecoration(
                        labelText: 'Observaciones (opcional)',
                        prefixIcon: Icon(Icons.note_outlined, color: Colors.grey[600]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Color(0xFF2E7D32)),
                        ),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[600],
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  child: Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final cantidad = int.tryParse(cantidadCtrl.text) ?? 0;
                    final observaciones = obsCtrl.text.trim();

                    if (cantidad <= 0 || productoDialog == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Debe seleccionar un producto y cantidad > 0'),
                          backgroundColor: Colors.orange[800],
                        ),
                      );
                      return;
                    }

                    if (tipo == 'SALIDA' && departamentoSeleccionado == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Debe seleccionar un departamento'),
                          backgroundColor: Colors.orange[800],
                        ),
                      );
                      return;
                    }

                    if (tipo == 'SALIDA' && cantidad > (productoDialog!.stock)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Stock insuficiente'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    
                    try {
                      await ApiService.registrarMovimiento(
                        codigoProducto: productoDialog!.id,
                        tipo: tipo,
                        cantidad: cantidad,
                        registradoPor: usuarioSesion,
                        entregadoA: tipo == 'ENTRADA' 
                            ? usuarioSesion  // <-- Usuario que inició sesión
                            : departamentoSeleccionado!.nombre,
                        agenciaId: agenciaGlobal!.id, 
                        observaciones: observaciones,
                      );
                      Navigator.pop(context);
                      _refrescarKardex();
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$tipo registrada exitosamente'),
                          backgroundColor: Color(0xFF2E7D32),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error al registrar movimiento: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tipo == 'ENTRADA' ? Colors.green : Colors.redAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: Text('Guardar'),
                )
              ],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('Registro Kardex', style: TextStyle(fontSize: 18)),
            if (agenciaGlobal != null)
              Text(
                agenciaGlobal!.nombre,
                style: TextStyle(fontSize: 12, color: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.8)),
              )
            else
              TextButton(
                onPressed: _navegarASeleccionAgencia,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                ),
                child: Text(
                  'Seleccionar Agencia',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.yellow[200],
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        ),
        centerTitle: true,
        elevation: 2,
        actions: [
          if (agenciaGlobal != null)
            IconButton(
              icon: Icon(Icons.store, color: Colors.white),
              onPressed: _navegarASeleccionAgencia,
              tooltip: 'Cambiar Agencia',
            ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _refrescarKardex,
            tooltip: 'Refrescar',
          ),
        ],
      ),
      body: Column(
        children: [
          // Botones de acción
          Padding(
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: agenciaGlobal != null 
                    ? () => _registrarMovimiento('ENTRADA')
                    : null, // Deshabilitar si no hay agencia
                  style: ElevatedButton.styleFrom(
                    backgroundColor: agenciaGlobal != null ? Colors.green : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                  ),
                  icon: Icon(Icons.arrow_downward, size: 20),
                  label: Text(
                    'Nueva Entrada',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(width: 20),
                ElevatedButton.icon(
                  onPressed: agenciaGlobal != null 
                    ? () => _registrarMovimiento('SALIDA')
                    : null, // Deshabilitar si no hay agencia
                  style: ElevatedButton.styleFrom(
                    backgroundColor: agenciaGlobal != null ? Colors.redAccent : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                  ),
                  icon: Icon(Icons.arrow_upward, size: 20),
                  label: Text(
                    'Nueva Salida',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          
          // Lista de movimientos
          Expanded(
            child: FutureBuilder<List<MovimientoKardex>>(
              future: movimientosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF2E7D32)),
                        SizedBox(height: 16),
                        Text(
                          'Cargando movimientos...',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  );
                }
                
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 60, color: Colors.red),
                        SizedBox(height: 16),
                        Text(
                          'Error al cargar movimientos',
                          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          style: TextStyle(color: Colors.grey[500]),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _refrescarKardex,
                          child: Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }
                
                final movimientos = snapshot.data ?? [];
                
                if (movimientos.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_outlined, size: 80, color: Colors.grey[300]),
                        SizedBox(height: 20),
                        Text(
                          agenciaGlobal == null 
                            ? 'Selecciona una agencia primero'
                            : 'No hay movimientos registrados',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          agenciaGlobal == null
                            ? 'Presiona el botón de tienda para seleccionar'
                            : 'Registra una entrada o salida para comenzar',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                        if (agenciaGlobal == null)
                          SizedBox(height: 20),
                        if (agenciaGlobal == null)
                          ElevatedButton(
                            onPressed: _navegarASeleccionAgencia,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF2E7D32),
                            ),
                            child: Text('Seleccionar Agencia'),
                          ),
                      ],
                    ),
                  );
                }
                
                return ListView.builder(
                  padding: EdgeInsets.only(bottom: 20),
                  itemCount: movimientos.length,
                  itemBuilder: (context, index) {
                    final m = movimientos[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.all(16),
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: m.tipo == 'ENTRADA' 
                                ? Colors.green.withOpacity(0.1) 
                                : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            m.tipo == 'ENTRADA' ? Icons.arrow_downward : Icons.arrow_upward,
                            color: m.tipo == 'ENTRADA' ? Colors.green : Colors.red,
                            size: 28,
                          ),
                        ),
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Producto: ${m.productoNombre}', // Cambiado aquí
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[800],
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: m.tipo == 'ENTRADA' 
                                        ? Colors.green.withOpacity(0.1) 
                                        : Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    m.tipo,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: m.tipo == 'ENTRADA' ? Colors.green : Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Cantidad: ${m.cantidad}',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 8),
                            // Eliminé la línea que usaba 'entregadoA' que no existe
                            Text(
                              'Usuario: ${m.usuario}', // Usando campo que SÍ existe
                              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                            ),
                            if (m.observaciones != null && m.observaciones!.isNotEmpty) ...[
                              SizedBox(height: 4),
                              Text(
                                'Obs: ${m.observaciones}',
                                style: TextStyle(fontSize: 12, color: Colors.grey[500], fontStyle: FontStyle.italic),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
                                SizedBox(width: 4),
                                Text(
                                  '${m.fecha.toLocal()}'.split('.')[0],
                                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}