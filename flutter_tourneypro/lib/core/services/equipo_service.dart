import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/api_service.dart';

class EquipoService {
  final ApiService _api = ApiService();

  Future<List<Equipo>> getEquipos({String? nombre}) async {
    final params = <String, String>{};
    if (nombre != null && nombre.isNotEmpty) params['nombre'] = nombre;

    final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    final endpoint = params.isEmpty ? 'equipos' : 'equipos?$query';

    final data = await _api.get(endpoint);
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => Equipo.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Equipo> getEquipo(int id) async {
    final data = await _api.get('equipos/$id');
    final json = data is Map<String, dynamic> ? data : data['data'] as Map<String, dynamic>;
    return Equipo.fromJson(json);
  }
}
