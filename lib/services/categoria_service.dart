import '../models/models.dart';
import 'api_service.dart';

class CategoriaService {
  Future<List<Categoria>> getCategorias(String token) async {
    final response = await ApiService.get('/categorias', token);
    final data = response['data'] as List;
    return data.map((json) => Categoria.fromJson(json)).toList();
  }

  Future<int> crearCategoria(Categoria categoria, String token) async {
    final response = await ApiService.post('/categorias', categoria.toJson(), token);
    return response['data']['id'] as int;
  }

  Future<void> eliminarCategoria(int id, String token) async {
    await ApiService.delete('/categorias/$id', token);
  }

  Future<Saldo> getSaldo(String token) async {
    final response = await ApiService.get('/saldo', token);
    return Saldo.fromJson(response['data']);
  }

  Future<List<SaldoCategoria>> getSaldosPorCategoria(String token) async {
    final response = await ApiService.get('/categorias/saldos', token);
    final data = response['data'] as List;
    return data.map((json) => SaldoCategoria.fromJson(json)).toList();
  }
}