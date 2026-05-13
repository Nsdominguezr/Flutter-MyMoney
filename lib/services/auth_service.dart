import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'api_service.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _nombreKey = 'auth_nombre';
  static const String _userIdKey = 'auth_user_id';

  Future<void> saveAuth(String token, String nombre, int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_nombreKey, nombre);
    await prefs.setInt(_userIdKey, userId);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<String?> getNombre() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_nombreKey);
  }

  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_nombreKey);
    await prefs.remove(_userIdKey);
  }

  Future<Usuario> registro(String nombre, String email, String password) async {
    await ApiService.post('/registro', {
      'nombre': nombre,
      'email': email,
      'password': password,
    }, null);

    // tras registro hacer login automatico
    return login(email, password);
  }

  Future<Usuario> login(String email, String password) async {
    final response = await ApiService.post('/login', {
      'email': email,
      'password': password,
    }, null);

    // El backend retorna {"message": "...", "result": {"token": "...", "nombre": "..."}}
    // ApiService ya extrae result a data, así que access directly
    final data = response['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final nombre = data['nombre'] as String;

    await saveAuth(token, nombre, 0);

    return Usuario(id: 0, nombre: nombre, email: email);
  }
}