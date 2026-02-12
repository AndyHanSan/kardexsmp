import 'package:flutter/material.dart';
import 'package:kardexsmp/screens/reportes_avanzados_screen.dart';
import 'package:kardexsmp/screens/traslados_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/productos_screen.dart';
import 'screens/kardex_screen.dart';
import 'screens/usuarios_screen.dart';
import 'screens/seleccion_agencia_screen.dart';
import 'screens/reportes_screen.dart';
import '../models/agencia.dart';

// Variable global para la agencia seleccionada
Agencia? agenciaGlobal;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistema Kardex SMP',
      theme: ThemeData(
        primaryColor: Color(0xFF2E7D32),
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      
      // Ruta inicial es login
      home: LoginScreen(),

      // Definición de rutas
      routes: {
        '/home': (context) => HomeScreen(),
        '/seleccion-agencia': (context) => SeleccionAgenciaScreen(),
        '/productos': (context) => ProductosScreen(),
        '/kardex': (context) => KardexScreen(),
        '/usuarios': (context) => UsuariosScreen(),
        '/reportes': (context) => ReportesScreen(),
        '/reportes-avanzados': (context) => ReportesAvanzadosScreen(),
        '/traslados': (context) => TrasladosScreen(),
      },
    );
  }
}