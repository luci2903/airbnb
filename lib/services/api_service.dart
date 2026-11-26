import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class ApiResponse<T> {
  final bool isSuccess;
  final T? data;
  final String? errorMessage;
  final int? statusCode;

  ApiResponse({
    required this.isSuccess,
    this.data,
    this.errorMessage,
    this.statusCode,
  });

  factory ApiResponse.success(T data, {int? statusCode}) => ApiResponse(
        isSuccess: true,
        data: data,
        statusCode: statusCode,
      );

  factory ApiResponse.error(String message, {int? statusCode}) => ApiResponse(
        isSuccess: false,
        errorMessage: message,
        statusCode: statusCode,
      );
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Uri _buildUri(String endpoint) {
    String base = ApiConstants.baseUrl.trim();
    if (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    return Uri.parse('$base$endpoint');
  }

  Future<ApiResponse<dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    final uri = _buildUri(endpoint);
    developer.log('POST request: $uri', name: 'ApiService');
    developer.log('Body: ${jsonEncode(body)}', name: 'ApiService');

    try {
      final response = await http
          .post(
            uri,
            headers: ApiConstants.headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));

      developer.log('Response status [${response.statusCode}] from $uri', name: 'ApiService');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return ApiResponse.success(null, statusCode: response.statusCode);
        }
        try {
          final decoded = jsonDecode(response.body);
          return ApiResponse.success(decoded, statusCode: response.statusCode);
        } catch (_) {
          return ApiResponse.success(response.body, statusCode: response.statusCode);
        }
      } else if (response.statusCode == 503) {
        return ApiResponse.error(
          'Servidor localtunnel no disponible (503). Asegúrate que el backend esté encendido.',
          statusCode: 503,
        );
      } else {
        String err = 'Error ${response.statusCode}';
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map && decoded['mensaje'] != null) {
            err = decoded['mensaje'];
          } else if (decoded is Map && decoded['message'] != null) {
            err = decoded['message'];
          } else if (decoded is Map && decoded['error'] != null) {
            err = decoded['error'];
          }
        } catch (_) {
          err = response.body.isNotEmpty ? response.body : 'Error ${response.statusCode}';
        }
        return ApiResponse.error(err, statusCode: response.statusCode);
      }
    } catch (e) {
      developer.log('API post error: $e', name: 'ApiService');
      return ApiResponse.error('No se pudo conectar con el servidor: $e');
    }
  }

  Future<ApiResponse<dynamic>> get(String endpoint) async {
    final uri = _buildUri(endpoint);
    developer.log('GET request: $uri', name: 'ApiService');

    try {
      final response = await http
          .get(
            uri,
            headers: ApiConstants.headers,
          )
          .timeout(const Duration(seconds: 8));

      developer.log('Response status [${response.statusCode}] from $uri', name: 'ApiService');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return ApiResponse.success(null, statusCode: response.statusCode);
        }
        final decoded = jsonDecode(response.body);
        return ApiResponse.success(decoded, statusCode: response.statusCode);
      } else {
        return ApiResponse.error(
          'Error ${response.statusCode}: ${response.body}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      developer.log('API get error: $e', name: 'ApiService');
      return ApiResponse.error('No se pudo conectar con el servidor: $e');
    }
  }

  Future<ApiResponse<dynamic>> uploadMultipart(String endpoint, List<int> bytes, String filename) async {
    final uri = _buildUri(endpoint);
    developer.log('Upload multipart request to: $uri ($filename, ${bytes.length} bytes)', name: 'ApiService');

    try {
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll({
        'Accept': 'application/json',
        'bypass-tunnel-reminder': 'true',
        'Bypass-Tunnel-Reminder': 'true',
      });
      request.files.add(
        http.MultipartFile.fromBytes(
          'foto',
          bytes,
          filename: filename.isNotEmpty ? filename : 'foto.jpg',
        ),
      );

      final streamedResponse = await request.send().timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamedResponse);

      developer.log('Upload response [${response.statusCode}] from $uri: ${response.body}', name: 'ApiService');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          final decoded = jsonDecode(response.body);
          return ApiResponse.success(decoded, statusCode: response.statusCode);
        } catch (_) {
          return ApiResponse.success(response.body, statusCode: response.statusCode);
        }
      } else {
        return ApiResponse.error('Error al subir imagen: ${response.body}', statusCode: response.statusCode);
      }
    } catch (e) {
      developer.log('Upload multipart error: $e', name: 'ApiService');
      return ApiResponse.error('Error de conexión al subir imagen: $e');
    }
  }
}
