import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/api_service.dart';

class JugadorService {
  final ApiService _api = ApiService();

  Future<List<Jugador>> getJugadores({int? idEquipo, int? idUsuario}) async {
    final params = <String, String>{};
    if (idEquipo != null) params['idEquipo'] = idEquipo.toString();
    if (idUsuario != null) params['idUsuario'] = idUsuario.toString();

    final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    final endpoint = params.isEmpty ? 'jugadores' : 'jugadores?$query';

    final data = await _api.get(endpoint);
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => Jugador.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Jugador> getJugador(int id) async {
    final data = await _api.get('jugadores/$id');
    final json = data is Map<String, dynamic> ? data : data['data'] as Map<String, dynamic>;
    return Jugador.fromJson(json);
  }
}
