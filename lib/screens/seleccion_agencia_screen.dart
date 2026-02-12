import 'package:flutter/material.dart';
import '../models/agencia.dart';
import '../services/api_service.dart';
import '../main.dart'; // Importar el archivo principal

class SeleccionAgenciaScreen extends StatefulWidget {
  @override
  _SeleccionAgenciaScreenState createState() => _SeleccionAgenciaScreenState();
}

class _SeleccionAgenciaScreenState extends State<SeleccionAgenciaScreen> {
  List<Agencia> _agencias = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarAgencias();
  }

  Future<void> _cargarAgencias() async {
    try {
      final agencias = await ApiService.getAgencias();
      setState(() {
        _agencias = agencias;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _mostrarError('Error al cargar agencias: $e');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, size: 22, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(mensaje)),
          ],
        ),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  void _seleccionarAgencia(Agencia agencia) {
    // Guardar la agencia seleccionada globalmente
    agenciaGlobal = agencia;
    
    // Navegar al HomeScreen
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Seleccionar Agencia'),
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _agencias.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.store_mall_directory, size: 80, color: Colors.grey[300]),
                      SizedBox(height: 20),
                      Text(
                        'No hay agencias disponibles',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _cargarAgencias,
                        child: Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selecciona una agencia',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Selecciona la agencia con la que trabajarás',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 30),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _agencias.length,
                          itemBuilder: (context, index) {
                            final agencia = _agencias[index];
                            return Card(
                              margin: EdgeInsets.only(bottom: 15),
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.all(20),
                                leading: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Color(0xFF2E7D32).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      agencia.codigo,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  agencia.nombre,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 5),
                                    if (agencia.direccion != null)
                                      Text(
                                        agencia.direccion!,
                                        style: TextStyle(fontSize: 14),
                                      ),
                                  ],
                                ),
                                trailing: Icon(
                                  Icons.arrow_forward_ios,
                                  color: Color(0xFF2E7D32),
                                ),
                                onTap: () => _seleccionarAgencia(agencia),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}