import '../models/models.dart';
import 'api_service.dart';

class EstadisticaService {
  Future<List<Estadistica>> getEstadisticasGastos(String token) async {
    final response = await ApiService.get('/estadisticas/gastos', token);
    final data = response['data'] as List;
    return data.map((json) => Estadistica.fromJson(json)).toList();
  }
}