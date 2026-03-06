import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/api_service.dart';

class EstadisticaService {
  final ApiService _api = ApiService();

  Future<List<EstadisticaJugador>> getEstadisticas({
    int? idJugador,
    int? idTorneo,
    int? idEquipo,
  }) async {
    final params = <String, String>{};
    if (idJugador != null) params['idJugador'] = idJugador.toString();
    if (idTorneo != null) params['idTorneo'] = idTorneo.toString();
    if (idEquipo != null) params['idEquipo'] = idEquipo.toString();

    final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    final endpoint = params.isEmpty ? 'estadisticas' : 'estadisticas?$query';

    final data = await _api.get(endpoint);
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => EstadisticaJugador.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<EstadisticaJugador>> getRankingGoleadores({int? idTorneo}) async {
    final params = <String, String>{};
    if (idTorneo != null) params['idTorneo'] = idTorneo.toString();

    final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    final endpoint = params.isEmpty
        ? 'estadisticas/goleadores/ranking'
        : 'estadisticas/goleadores/ranking?$query';

    final data = await _api.get(endpoint);
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => EstadisticaJugador.fromJson(e as Map<String, dynamic>)).toList();
  }
}
