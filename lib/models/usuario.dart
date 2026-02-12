import 'dart:ui';

import 'package:flutter/material.dart';

class Usuario {
  final int id;
  final String usuario;
  final String nombreCompleto;
  final String rol;
  final int? agenciaId;
  final String? agenciaNombre;
  final bool puedeCambiarAgencia;
  final bool activo;
  
  Usuario({
    required this.id,
    required this.usuario,
    required this.nombreCompleto,
    required this.rol,
    this.agenciaId,
    this.agenciaNombre,
    required this.puedeCambiarAgencia,
    required this.activo,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      usuario: json['usuario'],
      nombreCompleto: json['nombre_completo'],
      rol: json['rol'],
      agenciaId: json['agencia_id'],
      agenciaNombre: json['agencia_nombre'],
      puedeCambiarAgencia: json['puede_cambiar_agencia'] ?? false,
      activo: json['activo'] ?? true,
    );
  }

  // Color según rol
  Color get colorRol {
    switch (rol) {
      case 'ADMIN':
        return Colors.red;
      case 'REPORTERO':
        return Colors.purple;
      case 'OPERADOR':
        return Colors.blue;
      case 'CONSULTOR':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // Icono según rol
  IconData get iconoRol {
    switch (rol) {
      case 'ADMIN':
        return Icons.admin_panel_settings;
      case 'REPORTERO':
        return Icons.analytics;
      case 'OPERADOR':
        return Icons.inventory;
      case 'CONSULTOR':
        return Icons.visibility;
      default:
        return Icons.person;
    }
  }

  // Nombre amigable del rol
  String get nombreRol {
    switch (rol) {
      case 'ADMIN':
        return 'Administrador';
      case 'REPORTERO':
        return 'Reportero';
      case 'OPERADOR':
        return 'Operador';
      case 'CONSULTOR':
        return 'Consultor';
      default:
        return rol;
    }
  }
}

// Para enviar al crear usuario
class UsuarioCreate {
  final String usuario;
  final String password;
  final String nombreCompleto;
  final String rol;
  final int? agenciaId;

  UsuarioCreate({
    required this.usuario,
    required this.password,
    required this.nombreCompleto,
    required this.rol,
    this.agenciaId,
  });

  Map<String, dynamic> toJson() {
    return {
      'usuario': usuario,
      'password': password,
      'nombre_completo': nombreCompleto,
      'rol': rol,
      'agencia_id': agenciaId,
    };
  }
}