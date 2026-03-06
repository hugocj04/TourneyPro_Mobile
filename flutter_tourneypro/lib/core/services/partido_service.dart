import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/api_service.dart';

class PartidoService {
  final ApiService _api = ApiService();

  Future<List<Partido>> getPartidos({
    int? idTorneo,
    String? estado,
    int? idEquipo,
  }) async {
    final params = <String, String>{
      'per_page': '1000',
    };
    if (idTorneo != null) params['idTorneo'] = idTorneo.toString();
    if (estado != null) params['estado'] = estado;
    if (idEquipo != null) params['idEquipo'] = idEquipo.toString();

    final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    final endpoint = 'partidos?$query';

    final data = await _api.get(endpoint);
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => Partido.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Partido> getPartido(int id) async {
    final data = await _api.get('partidos/$id');
    final Map<String, dynamic> json = (data is Map<String, dynamic> && data.containsKey('data'))
        ? data['data'] as Map<String, dynamic>
        : data as Map<String, dynamic>;
    return Partido.fromJson(json);
  }

  Future<List<EventoPartido>> getEventosByPartido(int idPartido) async {
    final data = await _api.get('partidos/$idPartido/eventos');
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => EventoPartido.fromJson(e as Map<String, dynamic>)).toList();
  }
}
