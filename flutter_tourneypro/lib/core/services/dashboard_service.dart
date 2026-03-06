import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/api_service.dart';

class DashboardService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getResumenMovil() async {
    final data = await _api.get('dashboard/resumen-movil');
    if (data is Map<String, dynamic> && data.containsKey('data')) {
      return data['data'] as Map<String, dynamic>;
    }
    return data is Map<String, dynamic> ? data : {};
  }

  Future<Map<String, dynamic>> getResumenTorneo(int idTorneo) async {
    final data = await _api.get('dashboard/torneo/$idTorneo');
    return data is Map<String, dynamic> ? data : {};
  }

  Future<List<Clasificacion>> getTablaPosiciones(int idTorneo) async {
    final data = await _api.get('dashboard/torneo/$idTorneo/tabla');
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => Clasificacion.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<EstadisticaJugador>> getGoleadores(int idTorneo) async {
    final data = await _api.get('dashboard/torneo/$idTorneo/goleadores');
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => EstadisticaJugador.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Map<String, dynamic>>> getMejorAtaque(int idTorneo) async {
    final data = await _api.get('dashboard/torneo/$idTorneo/mejor-ataque');
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getMejorDefensa(int idTorneo) async {
    final data = await _api.get('dashboard/torneo/$idTorneo/mejor-defensa');
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.cast<Map<String, dynamic>>();
  }

  Future<List<Partido>> getProximosPartidos(int idTorneo) async {
    final data = await _api.get('dashboard/torneo/$idTorneo/proximos-partidos');
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => Partido.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Partido>> getUltimosResultados(int idTorneo) async {
    final data = await _api.get('dashboard/torneo/$idTorneo/ultimos-resultados');
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => Partido.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> getEstadisticasEquipo(int idTorneo, int idEquipo) async {
    final data = await _api.get('dashboard/torneo/$idTorneo/equipo/$idEquipo');
    return data is Map<String, dynamic> ? data : {};
  }
}
