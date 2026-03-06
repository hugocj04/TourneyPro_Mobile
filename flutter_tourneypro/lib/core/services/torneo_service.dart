import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/api_service.dart';

class TorneoService {
  final ApiService _api = ApiService();

  Future<List<Torneo>> getTorneos({
    String? estado,
    String? nombre,
    int? idUsuarioCreador,
  }) async {
    final params = <String, String>{
      'per_page': '1000',
    };
    if (estado != null) params['estado'] = estado;
    if (nombre != null && nombre.isNotEmpty) params['nombre'] = nombre;
    if (idUsuarioCreador != null) {
      params['idUsuarioCreador'] = idUsuarioCreador.toString();
    }

    final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    final endpoint = 'torneos?$query';

    final data = await _api.get(endpoint);
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => Torneo.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Torneo> getTorneo(int id) async {
    final data = await _api.get('torneos/$id');
    final Map<String, dynamic> json = (data is Map<String, dynamic> && data.containsKey('data'))
        ? data['data'] as Map<String, dynamic>
        : data as Map<String, dynamic>;
    return Torneo.fromJson(json);
  }

  Future<Torneo> crearTorneo(Map<String, dynamic> body) async {
    final data = await _api.post('torneos', body);
    final Map<String, dynamic> json = (data is Map<String, dynamic> && data.containsKey('data'))
        ? data['data'] as Map<String, dynamic>
        : data as Map<String, dynamic>;
    return Torneo.fromJson(json);
  }

  Future<Torneo> actualizarTorneo(int id, Map<String, dynamic> body) async {
    final data = await _api.put('torneos/$id', body);
    final Map<String, dynamic> json = (data is Map<String, dynamic> && data.containsKey('data'))
        ? data['data'] as Map<String, dynamic>
        : data as Map<String, dynamic>;
    return Torneo.fromJson(json);
  }

  Future<void> eliminarTorneo(int id) async {
    await _api.delete('torneos/$id');
  }
}
