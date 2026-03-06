import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/api_service.dart';

class InscripcionService {
  final ApiService _api = ApiService();

  Future<List<InscripcionEquipo>> getInscripciones({
    int? idTorneo,
    int? idEquipo,
    String? estado,
  }) async {
    final params = <String, String>{};
    if (idTorneo != null) params['idTorneo'] = idTorneo.toString();
    if (idEquipo != null) params['idEquipo'] = idEquipo.toString();
    if (estado != null) params['estado'] = estado;

    final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    final endpoint = params.isEmpty ? 'inscripciones' : 'inscripciones?$query';

    final data = await _api.get(endpoint);
    final list = data is List ? data : (data['data'] as List? ?? []);
    return list.map((e) => InscripcionEquipo.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<InscripcionEquipo> inscribir({
    required int idTorneo,
    required int idEquipo,
  }) async {
    final data = await _api.post('inscripciones', {
      'idTorneo': idTorneo,
      'idEquipo': idEquipo,
    });
    final json = data is Map<String, dynamic> ? data : data['data'] as Map<String, dynamic>;
    return InscripcionEquipo.fromJson(json);
  }

  Future<InscripcionEquipo> actualizarEstado(int id, String estado) async {
    final data = await _api.put('inscripciones/$id', {'estado': estado});
    final json = data is Map<String, dynamic> ? data : data['data'] as Map<String, dynamic>;
    return InscripcionEquipo.fromJson(json);
  }
}
