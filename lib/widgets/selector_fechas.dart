import 'package:flutter/material.dart';
import '../services/date_picker_service.dart';

class SelectorFechas extends StatefulWidget {
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  final Function(DateTime?, DateTime?) onFechasCambiadas;
  final bool mostrarFechaCorte;
  final DateTime? fechaCorte;
  final Function(DateTime?)? onFechaCorteCambiada;

  const SelectorFechas({
    Key? key,
    this.fechaInicio,
    this.fechaFin,
    required this.onFechasCambiadas,
    this.mostrarFechaCorte = false,
    this.fechaCorte,
    this.onFechaCorteCambiada,
  }) : super(key: key);

  @override
  State<SelectorFechas> createState() => _SelectorFechasState();
}

class _SelectorFechasState extends State<SelectorFechas> {
  late DateTime? _fechaInicio;
  late DateTime? _fechaFin;
  late DateTime? _fechaCorte;

  @override
  void initState() {
    super.initState();
    _fechaInicio = widget.fechaInicio;
    _fechaFin = widget.fechaFin;
    _fechaCorte = widget.fechaCorte;
  }

  Future<void> _seleccionarFecha(BuildContext context, bool esInicio) async {
    final DateTime? picked = await DatePickerService.seleccionarFecha(
      context: context,
      initialDate: esInicio 
          ? _fechaInicio ?? DateTime.now().subtract(const Duration(days: 30))
          : _fechaFin ?? DateTime.now(),
      titulo: esInicio ? 'Seleccionar fecha inicio' : 'Seleccionar fecha fin',
    );
    
    if (picked != null) {
      setState(() {
        if (esInicio) {
          _fechaInicio = picked;
        } else {
          _fechaFin = picked;
        }
      });
      
      widget.onFechasCambiadas(_fechaInicio, _fechaFin);
    }
  }

  Future<void> _seleccionarFechaCorte(BuildContext context) async {
    final DateTime? picked = await DatePickerService.seleccionarFecha(
      context: context,
      initialDate: _fechaCorte ?? DateTime.now(),
      titulo: 'Seleccionar fecha de corte',
    );
    
    if (picked != null) {
      setState(() {
        _fechaCorte = picked;
      });
      
      if (widget.onFechaCorteCambiada != null) {
        widget.onFechaCorteCambiada!(_fechaCorte);
      }
    }
  }

  void _limpiarFechas() {
    setState(() {
      _fechaInicio = null;
      _fechaFin = null;
      _fechaCorte = null;
    });
    
    widget.onFechasCambiadas(null, null);
    if (widget.onFechaCorteCambiada != null) {
      widget.onFechaCorteCambiada!(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.mostrarFechaCorte 
                        ? 'Fecha de Corte' 
                        : 'Rango de Fechas',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (_fechaInicio != null || _fechaFin != null || _fechaCorte != null)
                    TextButton(
                      onPressed: _limpiarFechas,
                      child: const Text('Limpiar'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              
              if (widget.mostrarFechaCorte) ...[
                InkWell(
                  onTap: () => _seleccionarFechaCorte(context),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 20, color: Colors.grey[600]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _fechaCorte != null
                                ? 'Corte: ${_fechaCorte!.day}/${_fechaCorte!.month}/${_fechaCorte!.year}'
                                : 'Seleccionar fecha de corte',
                          ),
                        ),
                        if (_fechaCorte != null)
                          const Icon(Icons.check_circle, color: Colors.green, size: 20),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _seleccionarFecha(context, true),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today, size: 20, color: Colors.grey[600]),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _fechaInicio != null
                                      ? '${_fechaInicio!.day}/${_fechaInicio!.month}/${_fechaInicio!.year}'
                                      : 'Fecha inicio',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text('a', style: TextStyle(color: Color.fromARGB(255, 0, 0, 0))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () => _seleccionarFecha(context, false),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today, size: 20, color: Colors.grey[600]),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _fechaFin != null
                                      ? '${_fechaFin!.day}/${_fechaFin!.month}/${_fechaFin!.year}'
                                      : 'Fecha fin',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              
              if (!widget.mostrarFechaCorte && (_fechaInicio != null || _fechaFin != null)) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Filtrando desde ${_fechaInicio != null ? '${_fechaInicio!.day}/${_fechaInicio!.month}/${_fechaInicio!.year}' : 'siempre'} '
                    'hasta ${_fechaFin != null ? '${_fechaFin!.day}/${_fechaFin!.month}/${_fechaFin!.year}' : 'ahora'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[700],
                    ),
                  ),
                ),
              ],
              
              if (widget.mostrarFechaCorte && _fechaCorte != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Valores al ${_fechaCorte!.day}/${_fechaCorte!.month}/${_fechaCorte!.year}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green[700],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}