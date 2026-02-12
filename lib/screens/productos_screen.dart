import 'package:flutter/material.dart';
import 'package:kardexsmp/main.dart';
import '../models/producto.dart';
import '../services/api_service.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../models/agencia.dart';
import '../screens/seleccion_agencia_screen.dart';

class ProductosScreen extends StatefulWidget {
  final Agencia? agencia;
  const ProductosScreen({Key? key, this.agencia}) : super(key: key);
  @override
  _ProductosScreenState createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  Future<List<Producto>>? productosFuture;
  File? _imagenSeleccionadaDialog;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  void _cargarProductos() {
    setState(() {
      // Usar agenciaGlobal para filtrar
      productosFuture = ApiService.getProductos(
        agenciaId: agenciaGlobal?.id,
      );
    });
  }

  void _navegarASeleccionAgencia() {
    Navigator.push<Agencia>(
      context,
      MaterialPageRoute(builder: (context) => SeleccionAgenciaScreen()),
    ).then((agenciaSeleccionada) {
      if (agenciaSeleccionada != null) {
        setState(() {
          // widget.agencia ahora tiene la agencia seleccionada
        });
        _cargarProductos();
      }
    });
  }

  void _agregarProducto() {
    final agencia = agenciaGlobal;
    
    if (agencia == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Agencia no seleccionada'),
          content: Text('Debes seleccionar una agencia para crear productos.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Navegar directamente a selección de agencia
                Navigator.pushNamed(context, '/seleccion-agencia');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF2E7D32),
              ),
              child: Text('Seleccionar Agencia'),
            ),
          ],
        ),
      );
      return;
    }


    final nombreCtrl = TextEditingController();
    final codigoCtrl = TextEditingController();
    final stockCtrl = TextEditingController();

    _imagenSeleccionadaDialog = null;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF2E7D32),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.add_circle_outline, color: Colors.white, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nuevo Producto',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Agencia: ${agencia.nombre}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFF2E7D32).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Color(0xFF2E7D32).withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.store, color: Color(0xFF2E7D32), size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Agencia',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  agencia.nombre,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    TextField(
                      controller: codigoCtrl,
                      decoration: InputDecoration(
                        labelText: 'Código',
                        prefixIcon: Icon(Icons.qr_code, color: Colors.grey[600]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Color(0xFF2E7D32)),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    TextField(
                      controller: nombreCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: Icon(Icons.inventory_2_outlined, color: Colors.grey[600]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Color(0xFF2E7D32)),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    TextField(
                      controller: stockCtrl,
                      decoration: InputDecoration(
                        labelText: 'Stock inicial',
                        prefixIcon: Icon(Icons.inventory, color: Colors.grey[600]),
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
                    SizedBox(height: 20),
                    
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Imagen del Producto',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 12),
                          
                          if (_imagenSeleccionadaDialog != null)
                            Column(
                              children: [
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.grey[300]!),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(
                                      _imagenSeleccionadaDialog!,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10),
                                TextButton(
                                  onPressed: () {
                                    setStateDialog(() {
                                      _imagenSeleccionadaDialog = null;
                                    });
                                  },
                                  child: Text(
                                    'Eliminar imagen',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                Icon(Icons.photo_library_outlined, size: 60, color: Colors.grey[400]),
                                SizedBox(height: 8),
                                Text(
                                  'Sin imagen seleccionada',
                                  style: TextStyle(color: Colors.grey[500]),
                                ),
                              ],
                            ),
                          
                          SizedBox(height: 16),
                          
                          ElevatedButton.icon(
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                builder: (_) => SafeArea(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.all(16),
                                        child: Text(
                                          'Seleccionar imagen',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      ListTile(
                                        leading: Icon(Icons.camera_alt, color: Color(0xFF2E7D32)),
                                        title: Text('Tomar foto'),
                                        onTap: () async {
                                          Navigator.pop(context);
                                          final picked = await ImagePicker()
                                              .pickImage(source: ImageSource.camera);
                                          if (picked != null) {
                                            setStateDialog(() {
                                              _imagenSeleccionadaDialog = File(picked.path);
                                            });
                                          }
                                        },
                                      ),
                                      ListTile(
                                        leading: Icon(Icons.photo_library, color: Color(0xFF2E7D32)),
                                        title: Text('Galería'),
                                        onTap: () async {
                                          Navigator.pop(context);
                                          final picked = await ImagePicker()
                                              .pickImage(source: ImageSource.gallery);
                                          if (picked != null) {
                                            setStateDialog(() {
                                              _imagenSeleccionadaDialog = File(picked.path);
                                            });
                                          }
                                        },
                                      ),
                                      SizedBox(height: 8),
                                    ],
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[200],
                              foregroundColor: Colors.grey[800],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: Icon(Icons.add_photo_alternate_outlined),
                            label: Text('Seleccionar imagen'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _imagenSeleccionadaDialog = null;
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[600],
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  child: Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final nombre = nombreCtrl.text.trim();
                    final codigo = codigoCtrl.text.trim();
                    final stock = int.tryParse(stockCtrl.text) ?? 0;

                    if (nombre.isEmpty || codigo.isEmpty || stock <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Todos los campos son obligatorios y stock debe ser > 0'),
                          backgroundColor: Colors.orange[800],
                        ),
                      );
                      return;
                    }

                    try {
                      await ApiService.crearProducto(
                        codigo: codigo,
                        nombre: nombre,
                        stock: stock,
                        agenciaId: agencia.id,
                        imagen: _imagenSeleccionadaDialog,
                      );
                      
                      Navigator.of(context).pop();
                      setState(() {
                        _imagenSeleccionadaDialog = null;
                        _cargarProductos();
                      });
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Producto creado exitosamente'),
                          backgroundColor: Color(0xFF2E7D32),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error al guardar producto: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: Text('Guardar Producto'),
                ),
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

  void _verDetalleProducto(Producto p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetalleProductoScreen(producto: p),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('Productos', style: TextStyle(fontSize: 18)),
            if (agenciaGlobal!= null)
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
            onPressed: _cargarProductos,
            tooltip: 'Refrescar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _agregarProducto,
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        child: Icon(Icons.add),
        tooltip: 'Agregar Producto',
      ),
      body: FutureBuilder<List<Producto>>(
        future: productosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF2E7D32)),
                  SizedBox(height: 16),
                  Text(
                    'Cargando productos...',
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
                    'Error al cargar productos',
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
                    onPressed: _cargarProductos,
                    child: Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          
          final productos = snapshot.data ?? [];
          
          if (productos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_outlined, size: 80, color: Colors.grey[300]),
                  SizedBox(height: 20),
                  Text(
                    'No hay productos registrados',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    agenciaGlobal == null 
                      ? 'Selecciona una agencia primero'
                      : 'Presiona el botón + para agregar productos',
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
            padding: EdgeInsets.only(bottom: 80),
            itemCount: productos.length,
            itemBuilder: (context, index) {
              final p = productos[index];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.all(12),
                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[100],
                    ),
                    child: p.imagen != null && p.imagen!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              'http://192.168.3.37:8000/uploads/${p.imagen}',
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Center(
                                  child: CircularProgressIndicator(
                                    value: loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 30,
                                    color: Colors.grey[400],
                                  ),
                                );
                              },
                            ),
                          )
                        : Center(
                            child: Icon(
                              Icons.inventory_2_outlined,
                              size: 30,
                              color: Colors.grey[400],
                            ),
                          ),
                  ),
                  title: Text(
                    p.nombre,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4),
                      Text(
                        'Código: ${p.codigo}',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Creado por: ${p.creadoPor}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.stock > 10 
                              ? Colors.green.withOpacity(0.1) 
                              : p.stock > 0 
                                ? Colors.orange.withOpacity(0.1) 
                                : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${p.stock}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: p.stock > 10 
                                ? Colors.green 
                                : p.stock > 0 
                                  ? Colors.orange 
                                  : Colors.red,
                          ),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Stock',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                  onTap: () => _verDetalleProducto(p),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class DetalleProductoScreen extends StatelessWidget {
  final Producto producto;

  const DetalleProductoScreen({required this.producto});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Detalle del Producto',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey[100],
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: producto.imagen != null && producto.imagen!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          'http://192.168.3.37:8000/uploads/${producto.imagen}',
                          width: 200,
                          height: 200,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.broken_image, size: 60, color: Colors.grey[400]),
                                  SizedBox(height: 8),
                                  Text(
                                    'Error al cargar imagen',
                                    style: TextStyle(color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_not_supported, size: 60, color: Colors.grey[400]),
                            SizedBox(height: 8),
                            Text(
                              'Sin imagen',
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            SizedBox(height: 30),
            
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoItem('Nombre', producto.nombre, Icons.label_important_outline),
                    SizedBox(height: 16),
                    _buildInfoItem('Código', producto.codigo, Icons.qr_code),
                    SizedBox(height: 16),
                    _buildInfoItem('Stock', '${producto.stock}', Icons.inventory),
                    SizedBox(height: 16),
                    _buildInfoItem('Creado por', producto.creadoPor, Icons.person_outline),
                    SizedBox(height: 16),
                    _buildInfoItem('Fecha de creación', producto.fechaCreacion.toString(), Icons.calendar_today),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                ),
                icon: Icon(Icons.arrow_back),
                label: Text('Volver a Productos'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Color(0xFF2E7D32).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: Color(0xFF2E7D32)),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[800],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}