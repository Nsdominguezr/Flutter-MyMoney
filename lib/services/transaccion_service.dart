import '../models/models.dart';
import 'api_service.dart';

class TransaccionService {
  Future<int> crearTransaccion(Transaccion transaccion, String token) async {
    final response = await ApiService.post('/transacciones', transaccion.toJson(), token);
    return response['data']['id'] as int;
  }

  Future<List<Transaccion>> getTransacciones(String token) async {
    final response = await ApiService.get('/transacciones', token);
    final data = response['data'] as List;
    return data.map((json) => Transaccion.fromJson(json)).toList();
  }

  Future<void> eliminarTransaccion(int id, String token) async {
    await ApiService.delete('/transacciones/$id', token);
  }
}