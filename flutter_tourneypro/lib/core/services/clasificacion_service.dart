import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/api_service.dart';

class ClasificacionService {
  final ApiService _api = ApiService();

  Future<List<Clasificacion>> getClasificaciones({
    int? idTorneo,
    int? idEquipo,
  }) async {
    final params = <String, String>{};
    if (idTorneo != null) params['idTorneo'] = idTorneo.toString();
    if (idEquipo != null) params['idEquipo'] = idEquipo.toString();

    final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    final endpoint = params.isEmpty ? 'clasificaciones' : 'clasificaciones?$query';

    final data = await _api.get(endpoint);
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => Clasificacion.fromJson(e as Map<String, dynamic>)).toList();
  }
}
