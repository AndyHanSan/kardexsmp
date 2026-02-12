import 'package:flutter/material.dart';
import '/services/api_service.dart';
import 'package:kardexsmp/main.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime? _currentBackPressTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (agenciaGlobal == null) {
        _navegarASeleccionAgencia();
      }
    });
  }
  void _navegarASeleccionAgencia() {
    Navigator.pushReplacementNamed(context, '/seleccion-agencia');
  }

  Future<bool> _onWillPop() async {
    DateTime now = DateTime.now();
    if (_currentBackPressTime == null ||
        now.difference(_currentBackPressTime!) > Duration(seconds: 2)) {
      _currentBackPressTime = now;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Presiona nuevamente para salir'),
          duration: Duration(seconds: 2),
        ),
      );
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: _buildAppBar(),
        body: _buildBody(),
        drawer: _buildDrawer(context),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Column(
        children: [
          Text(
            'Kardex SMP',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          if (agenciaGlobal!= null)
            Text(
              agenciaGlobal!.nombre,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
        ],
      ),
      centerTitle: true,
      elevation: 2,
      actions: [
        IconButton(
          icon: Icon(Icons.notifications_outlined),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('No hay notificaciones nuevas')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tarjeta de bienvenida
            _buildWelcomeCard(),
            SizedBox(height: 30),
            
            // Título del menú
            Padding(
              padding: EdgeInsets.only(left: 8, bottom: 16),
              child: Text(
                'Módulos del Sistema',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                ),
              ),
            ),
            
            // Grid de módulos
            Container(
              height: 10000,
              child: GridView.count(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.0,
                children: _buildMenuCards(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2E7D32),
            Color(0xFF1B5E20),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Icon(
                  Icons.person,
                  size: 32,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¡Bienvenido/a!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      ApiService.usuarioSesion.isNotEmpty ? ApiService.usuarioSesion : 'Usuario',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    SizedBox(height: 4),
                      Text(
                        'Agencia: ${agenciaGlobal!.nombre}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          if (agenciaGlobal != null)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.store, size: 16, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    agenciaGlobal!.nombre,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: 8),
          Text(
            'Sistema de Control de Inventario',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMenuCards() {
    List<Map<String, dynamic>> menuItems = [ ];

    // PRODUCTOS - Solo ADMIN, REPORTERO, OPERADOR, CONSULTOR (solo ver)
    if (ApiService.rolSesion != 'CONSULTOR') {
      menuItems.add({
        'icon': Icons.inventory_2_outlined,
        'title': 'Productos',
        'route': '/productos',
        'color': const Color(0xFF2196F3),
        'description': ApiService.rolSesion == 'CONSULTOR' ? 'Solo lectura' : 'Gestión de inventario',
        'enabled': true,
      });
    } else {
      // Consultor solo ve, no edita - implementar modo solo lectura
      menuItems.add({
        'icon': Icons.visibility,
        'title': 'Productos',
        'route': '/productos',
        'color': Colors.grey,
        'description': 'Solo lectura',
        'enabled': true,
      });
    }

    // KARDEX - Todos los roles
    menuItems.add({
      'icon': Icons.compare_arrows_outlined,
      'title': 'Kardex',
      'route': '/kardex',
      'color': const Color(0xFF9C27B0),
      'description': 'Movimientos',
      'enabled': true,
    });
    // TRASLADOS - Todos pueden ver (con restricciones)
    menuItems.add({
      'icon': Icons.swap_horiz,
      'title': 'Traslados',
      'route': '/traslados',
      'color': Colors.blue,
      'description': 'Mover stock',
      'enabled': ApiService.rolSesion != 'CONSULTOR', // Consultor no puede trasladar
    });
    // USUARIOS - Solo ADMIN
      if (ApiService.rolSesion == 'ADMIN') {
        menuItems.add({
          'icon': Icons.people_outline,
          'title': 'Usuarios',
          'route': '/usuarios',
          'color': const Color(0xFFFF9800),
          'description': 'Gestión de usuarios',
          'enabled': true,
        });
      }

    // REPORTES - ADMIN y REPORTERO
    if (ApiService.rolSesion == 'ADMIN' || ApiService.rolSesion == 'REPORTERO') {
      menuItems.add({
        'icon': Icons.bar_chart_outlined,
        'title': 'Reportes',
        'route': '/reportes',
        'color': const Color(0xFF673AB7),
        'description': 'Estadísticas',
        'enabled': true,
      });
      
      menuItems.add({
        'icon': Icons.analytics,
        'title': 'Reportes Avanzados',
        'route': '/reportes-avanzados',
        'color': const Color(0xFF9C27B0),
        'description': 'Valorizado, rotación, tendencias',
        'enabled': true,
      });
    }

    // CAMBIAR AGENCIA - Solo ADMIN y REPORTERO (los que pueden)
    if (ApiService.puedeCambiarAgencia) {
      menuItems.add({
        'icon': Icons.store_outlined,
        'title': 'Cambiar Agencia',
        'route': '/seleccion-agencia',
        'color': const Color(0xFF4CAF50),
        'description': 'Cambiar agencia de trabajo',
        'enabled': true,
      });
    }

    return menuItems.map((item) {
      return _buildMenuCard(
        icon: item['icon'],
        title: item['title'],
        route: item['route'],
        color: item['color'],
        description: item['description'],
        enabled: item['enabled'],
      );
    }).toList();
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String route,
    required Color color,
    required String description,
    required bool enabled,
  }) {
    return Material(
      borderRadius: BorderRadius.circular(16),
      elevation: enabled ? 4 : 2,
      color: Colors.white,
      child: InkWell(
        onTap: enabled
            ? () => Navigator.pushNamed(context, route)
            : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$title - En desarrollo')),
                );
              },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: enabled ? color : Colors.grey[400],
                ),
              ),
              SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: enabled ? Colors.grey[800] : Colors.grey[400],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 6),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: enabled ? Colors.grey[600] : Colors.grey[400],
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header del drawer
          Container(
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2E7D32),
                  Color(0xFF1B5E20),
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  ApiService.usuarioSesion,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  ApiService.rolSesion,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          
          // Opciones del menú
          ListTile(
            leading: Icon(Icons.home, color: Color(0xFF2E7D32)),
            title: Text('Inicio'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          
          ListTile(
            leading: Icon(Icons.store, color: Colors.grey[700]),
            title: Text('Cambiar Agencia'),
            subtitle: agenciaGlobal != null
                ? Text(agenciaGlobal!.nombre)
                : null,
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/seleccion-agencia');
            },
          ),
          
          Divider(height: 20),
          
          // Cerrar sesión
          ListTile(
            leading: Icon(Icons.logout, color: Colors.redAccent),
            title: Text('Cerrar Sesión', style: TextStyle(color: Colors.redAccent)),
            onTap: _confirmLogout,
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cerrar Sesión'),
        content: Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            child: Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    // Limpiar datos de sesión
    ApiService.usuarioSesion = '';
    ApiService.rolSesion = '';
    agenciaGlobal = null;
    
    // Navegar a login
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }
}