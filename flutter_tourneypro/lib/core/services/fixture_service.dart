import 'package:flutter_tourneypro/core/services/api_service.dart';

class FixtureService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> generarFixture(
    int idTorneo,
    String fechaInicio, {
    int diasEntreFechas = 7,
    String horaInicio = '15:00',
    String lugar = 'Por definir',
  }) async {
    final data = await _api.post(
      'fixture/generar',
      {
        'idTorneo': idTorneo,
        'fechaInicio': fechaInicio.length >= 10 ? fechaInicio.substring(0, 10) : fechaInicio,
        'diasEntreFechas': diasEntreFechas,
        'horaInicio': horaInicio,
        'lugar': lugar,
      },
    );
    return data as Map<String, dynamic>;
  }

  Future<void> limpiarFixture(int idTorneo) async {
    await _api.post(
      'fixture/limpiar',
      {'idTorneo': idTorneo},
    );
  }
}
