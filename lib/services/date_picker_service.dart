import 'package:flutter/material.dart';
import '../widgets/date_picker_dialog.dart';

class DatePickerService {
  static Future<DateTime?> seleccionarFecha({
    required BuildContext context,
    DateTime? initialDate,
    String titulo = 'Seleccionar fecha',
  }) async {
    return await showDialog<DateTime>(
      context: context,
      builder: (context) => SimpleDatePickerDialog(
        initialDate: initialDate,
        titulo: titulo,
      ),
    );
  }
}