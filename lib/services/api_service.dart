import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Cambia esta URL por la IP de tu servidor cuando deployes el backend
  // Para desarrollo local en Linux: usa tu IP local (ej: 192.168.1.x) o cambia el backend a 0.0.0.0
  static const String baseUrl = 'http://192.168.1.4:5000/api';

  static Map<String, String> headers(String? token) {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> get(String endpoint, String? token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers(token),
      ).timeout(const Duration(seconds: 10));
      return _handleResponse(response);
    } catch (e) {
      throw ApiException(statusCode: 0, message: 'Error de conexión: $e');
    }
  }

  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
    String? token,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers(token),
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));
      return _handleResponse(response);
    } catch (e) {
      throw ApiException(statusCode: 0, message: 'Error de conexión: $e');
    }
  }

  static Future<Map<String, dynamic>> delete(String endpoint, String? token) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers(token),
      ).timeout(const Duration(seconds: 10));
      return _handleResponse(response);
    } catch (e) {
      throw ApiException(statusCode: 0, message: 'Error de conexión: $e');
    }
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // El backend retorna {"message": "...", "result": [...], "status": "success"}
      // Necesitamos extraer "result" que es donde están los datos
      if (data.containsKey('result')) {
        return {'data': data['result']};
      }
      return data;
    } else {
      throw ApiException(
        statusCode: response.statusCode,
        message: data['message'] ?? 'Error desconocido',
      );
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}