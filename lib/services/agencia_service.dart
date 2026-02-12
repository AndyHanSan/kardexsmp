import 'package:flutter/material.dart';
import '../models/agencia.dart';

class AgenciaService with ChangeNotifier {
  static final AgenciaService _instance = AgenciaService._internal();
  factory AgenciaService() => _instance;
  AgenciaService._internal();

  Agencia? _agenciaSeleccionada;

  Agencia? get agenciaSeleccionada => _agenciaSeleccionada;

  void seleccionarAgencia(Agencia agencia) {
    _agenciaSeleccionada = agencia;
    notifyListeners();
  }

  void limpiarAgencia() {
    _agenciaSeleccionada = null;
    notifyListeners();
  }

  bool get tieneAgencia => _agenciaSeleccionada != null;
}