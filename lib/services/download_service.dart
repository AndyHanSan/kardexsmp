import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_filex/open_filex.dart';


class DownloadService {
  static final Dio _dio = Dio();
  static const String baseUrl = 'http://192.168.3.37:8000';

  static Future<void> downloadReport({
    required String tipoReporte,
    required int? agenciaId,
    String? fechaInicio,
    String? fechaFin,
    required Function(String) onSuccess,
    required Function(String) onError,
  }) async {
    try {
      // En Windows, descargamos directo a Descargas sin permisos
      if (Platform.isWindows) {
        await _downloadWindows(tipoReporte, agenciaId, fechaInicio, fechaFin, onSuccess, onError);
        return;
      }
      
      // En Android/iOS, manejamos permisos
      if (Platform.isAndroid || Platform.isIOS) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          onError('Permiso de almacenamiento denegado');
          return;
        }
      }

      // Construir URL
      String url = '$baseUrl/exportar/$tipoReporte/csv';
      String queryParams = '';
      
      if (agenciaId != null) queryParams += 'agencia_id=$agenciaId&';
      if (fechaInicio != null) queryParams += 'fecha_inicio=$fechaInicio&';
      if (fechaFin != null) queryParams += 'fecha_fin=$fechaFin&';
      
      if (queryParams.isNotEmpty) {
        url += '?${queryParams.substring(0, queryParams.length - 1)}';
      }

      // Obtener directorio de descargas
      Directory? directory;
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      } else {
        directory = await getDownloadsDirectory();
      }

      if (directory == null) {
        onError('No se pudo acceder al directorio de descargas');
        return;
      }

      // Nombre del archivo
      String fileName = '${tipoReporte}_${DateTime.now().millisecondsSinceEpoch}.csv';
      String savePath = '${directory.path}/$fileName';

      // Descargar archivo
      await _dio.download(
        url,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = (received / total * 100).toStringAsFixed(0);
            print('📥 Descargando: $progress%');
          }
        },
      );

      print('✅ Archivo guardado en: $savePath');

      // Abrir el archivo
      final result = await OpenFilex.open(savePath);
      
      if (result.type == ResultType.done) {
        onSuccess('Reporte descargado exitosamente');
      } else {
        onSuccess('Reporte descargado en: Descargas/$fileName'); // Mensaje más amigable
      }

    } on DioException catch (e) {
      onError('Error de conexión: ${e.message}');
    } catch (e) {
      onError('Error inesperado: $e');
    }
  }

  // Método específico para Windows (más simple y directo)
  static Future<void> _downloadWindows(
    String tipoReporte,
    int? agenciaId,
    String? fechaInicio,
    String? fechaFin,
    Function(String) onSuccess,
    Function(String) onError,
  ) async {
    try {
      // Construir URL
      String url = '$baseUrl/exportar/$tipoReporte/csv';
      String queryParams = '';
      
      if (agenciaId != null) queryParams += 'agencia_id=$agenciaId&';
      if (fechaInicio != null) queryParams += 'fecha_inicio=$fechaInicio&';
      if (fechaFin != null) queryParams += 'fecha_fin=$fechaFin&';
      
      if (queryParams.isNotEmpty) {
        url += '?${queryParams.substring(0, queryParams.length - 1)}';
      }

      print('📥 Windows: Abriendo URL en navegador');
      print('🔗 $url');

      // En Windows, simplemente abrimos la URL en el navegador
      // El navegador manejará la descarga automáticamente
      await Process.start(
        'cmd',
        ['/c', 'start', url],
        runInShell: true,
      );

      onSuccess('Descarga iniciada en el navegador');
      
    } catch (e) {
      onError('Error en Windows: $e');
    }
  }

  // Métodos específicos para cada tipo de reporte
  static Future<void> downloadInventario({
    required int? agenciaId,
    required Function(String) onSuccess,
    required Function(String) onError,
  }) async {
    await downloadReport(
      tipoReporte: 'inventario',
      agenciaId: agenciaId,
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  static Future<void> downloadMovimientos({
    required int? agenciaId,
    String? fechaInicio,
    String? fechaFin,
    required Function(String) onSuccess,
    required Function(String) onError,
  }) async {
    await downloadReport(
      tipoReporte: 'movimientos',
      agenciaId: agenciaId,
      fechaInicio: fechaInicio,
      fechaFin: fechaFin,
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  static Future<void> downloadDepartamentos({
    required int? agenciaId,
    required Function(String) onSuccess,
    required Function(String) onError,
  }) async {
    await downloadReport(
      tipoReporte: 'departamentos',
      agenciaId: agenciaId,
      onSuccess: onSuccess,
      onError: onError,
    );
  }
}