import 'package:flutter/material.dart';
import 'package:kardexsmp/main.dart';
import 'package:kardexsmp/models/usuario.dart';
import 'package:kardexsmp/models/agencia.dart';
import 'package:kardexsmp/services/api_service.dart';

class UsuariosScreen extends StatefulWidget {
  @override
  _UsuariosScreenState createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
  List<Usuario> _usuarios = [];
  List<Agencia> _agencias = [];
  bool _isLoading = false;
  bool _isLoadingAgencias = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    await Future.wait([
      _cargarUsuarios(),
      _cargarAgencias(),
    ]);
  }

  Future<void> _cargarUsuarios() async {
    setState(() => _isLoading = true);
    try {
      _usuarios = await ApiService.getUsuarios();
    } catch (e) {
      _mostrarError('Error al cargar usuarios: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _cargarAgencias() async {
    setState(() => _isLoadingAgencias = true);
    try {
      _agencias = await ApiService.getAgencias();
    } catch (e) {
      print('Error cargando agencias: $e');
    } finally {
      setState(() => _isLoadingAgencias = false);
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

  @override
  Widget build(BuildContext context) {
    final bool esAdmin = ApiService.rolSesion == 'ADMIN';
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Usuarios'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarUsuarios,
          ),
        ],
      ),
      floatingActionButton: esAdmin
          ? FloatingActionButton(
              onPressed: () => _mostrarDialogoUsuario(),
              backgroundColor: const Color(0xFF2E7D32),
              child: const Icon(Icons.person_add),
              tooltip: 'Nuevo Usuario',
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _usuarios.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 60, color: Colors.grey[300]),
                      const SizedBox(height: 20),
                      const Text('No hay usuarios registrados'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _usuarios.length,
                  itemBuilder: (context, index) {
                    final usuario = _usuarios[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: usuario.colorRol.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            usuario.iconoRol,
                            color: usuario.colorRol,
                            size: 28,
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              usuario.nombreCompleto,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: usuario.colorRol.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                usuario.nombreRol,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: usuario.colorRol,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Usuario: ${usuario.usuario}'),
                            if (usuario.agenciaNombre != null)
                              Text('Agencia: ${usuario.agenciaNombre}')
                            else if (usuario.rol == 'ADMIN' || usuario.rol == 'REPORTERO')
                              const Text('Agencia: Todas'),
                            Text(
                              usuario.activo ? 'Activo' : 'Inactivo',
                              style: TextStyle(
                                color: usuario.activo ? Colors.green : Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        trailing: esAdmin
                            ? IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _mostrarDialogoUsuario(usuario: usuario),
                              )
                            : null,
                      ),
                    );
                  },
                ),
    );
  }

  void _mostrarDialogoUsuario({Usuario? usuario}) {
    final esEdicion = usuario != null;
    
    final nombreCtrl = TextEditingController(text: usuario?.nombreCompleto ?? '');
    final userCtrl = TextEditingController(text: esEdicion ? usuario?.usuario : '');
    final passCtrl = TextEditingController();
    
    String rolSeleccionado = usuario?.rol ?? 'OPERADOR';
    int? agenciaSeleccionadaId = usuario?.agenciaId;
    bool activo = usuario?.activo ?? true;
    
    final List<String> roles = ['ADMIN', 'REPORTERO', 'OPERADOR', 'CONSULTOR'];
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(esEdicion ? 'Editar Usuario' : 'Nuevo Usuario'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nombreCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre completo',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: userCtrl,
                      enabled: !esEdicion,
                      decoration: InputDecoration(
                        labelText: 'Usuario',
                        prefixIcon: const Icon(Icons.account_circle),
                        enabledBorder: esEdicion
                            ? OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey[300]!),
                              )
                            : null,
                      ),
                    ),
                    if (!esEdicion) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: Icon(Icons.lock),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    
                    // Selector de Rol
                    DropdownButtonFormField<String>(
                      value: rolSeleccionado,
                      decoration: const InputDecoration(
                        labelText: 'Rol',
                        prefixIcon: Icon(Icons.admin_panel_settings),
                      ),
                      items: roles.map((rol) {
                        String nombreRol = '';
                        switch (rol) {
                          case 'ADMIN': nombreRol = 'Administrador'; break;
                          case 'REPORTERO': nombreRol = 'Reportero'; break;
                          case 'OPERADOR': nombreRol = 'Operador'; break;
                          case 'CONSULTOR': nombreRol = 'Consultor'; break;
                        }
                        return DropdownMenuItem(
                          value: rol,
                          child: Text('$rol - $nombreRol'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() {
                          rolSeleccionado = value!;
                          // Si es ADMIN o REPORTERO, puede cambiar agencia
                          if (value == 'ADMIN' || value == 'REPORTERO') {
                            agenciaSeleccionadaId = null;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Selector de Agencia (solo si NO es ADMIN/REPORTERO)
                    if (rolSeleccionado != 'ADMIN' && rolSeleccionado != 'REPORTERO') ...[
                      _isLoadingAgencias
                          ? const CircularProgressIndicator()
                          : DropdownButtonFormField<int?>(
                              value: agenciaSeleccionadaId,
                              decoration: const InputDecoration(
                                labelText: 'Agencia asignada',
                                prefixIcon: Icon(Icons.store),
                              ),
                              hint: const Text('Seleccionar agencia'),
                              items: [
                                ..._agencias.map((a) => DropdownMenuItem(
                                      value: a.id,
                                      child: Text(a.nombre),
                                    )),
                              ],
                              onChanged: (value) {
                                setStateDialog(() {
                                  agenciaSeleccionadaId = value;
                                });
                              },
                            ),
                    ],
                    
                    if (esEdicion) ...[
                      const SizedBox(height: 16),
                      CheckboxListTile(
                        title: const Text('Usuario activo'),
                        value: activo,
                        onChanged: (value) {
                          setStateDialog(() {
                            activo = value!;
                          });
                        },
                        secondary: Icon(
                          activo ? Icons.check_circle : Icons.cancel,
                          color: activo ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (esEdicion) {
                      await _actualizarUsuario(
                        id: usuario.id,
                        nombre: nombreCtrl.text,
                        rol: rolSeleccionado,
                        agenciaId: agenciaSeleccionadaId,
                        activo: activo,
                      );
                    } else {
                      await _crearUsuario(
                        usuario: userCtrl.text,
                        password: passCtrl.text,
                        nombre: nombreCtrl.text,
                        rol: rolSeleccionado,
                        agenciaId: agenciaSeleccionadaId,
                      );
                    }
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                  ),
                  child: Text(esEdicion ? 'Actualizar' : 'Crear'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _crearUsuario({
    required String usuario,
    required String password,
    required String nombre,
    required String rol,
    int? agenciaId,
  }) async {
    try {
      final result = await ApiService.crearUsuarioConRol(
        UsuarioCreate(
          usuario: usuario,
          password: password,
          nombreCompleto: nombre,
          rol: rol,
          agenciaId: agenciaId,
        ),
      );
      
      if (result['ok'] == true) {
        _cargarUsuarios();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Usuario creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _mostrarError(result['msg']);
      }
    } catch (e) {
      _mostrarError('Error: $e');
    }
  }

  Future<void> _actualizarUsuario({
    required int id,
    required String nombre,
    required String rol,
    int? agenciaId,
    required bool activo,
  }) async {
    try {
      final result = await ApiService.actualizarUsuario(
        id: id,
        nombreCompleto: nombre,
        rol: rol,
        agenciaId: agenciaId,
        activo: activo,
      );
      
      if (result['ok'] == true) {
        _cargarUsuarios();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Usuario actualizado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _mostrarError(result['msg']);
      }
    } catch (e) {
      _mostrarError('Error: $e');
    }
  }
}