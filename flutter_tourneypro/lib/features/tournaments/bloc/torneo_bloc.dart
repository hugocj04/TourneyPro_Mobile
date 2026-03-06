import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/torneo_service.dart';
import 'package:flutter_tourneypro/core/services/partido_service.dart';
import 'package:flutter_tourneypro/core/services/dashboard_service.dart';

part 'torneo_event.dart';
part 'torneo_state.dart';

class TorneoBloc extends Bloc<TorneoEvent, TorneoState> {
  final TorneoService _torneoService;
  final PartidoService _partidoService;
  final DashboardService _dashboardService;

  TorneoBloc({
    TorneoService? torneoService,
    PartidoService? partidoService,
    DashboardService? dashboardService,
  })  : _torneoService = torneoService ?? TorneoService(),
        _partidoService = partidoService ?? PartidoService(),
        _dashboardService = dashboardService ?? DashboardService(),
        super(TorneoInitial()) {
    on<TorneoListRequested>(_onListRequested);
    on<TorneoDetailRequested>(_onDetailRequested);
  }

  Future<void> _onListRequested(
    TorneoListRequested event,
    Emitter<TorneoState> emit,
  ) async {
    emit(TorneoLoading());
    try {
      final torneos = await _torneoService.getTorneos(
        estado: event.estado,
        nombre: event.nombre,
        idUsuarioCreador: event.idUsuarioCreador,
      );
      emit(TorneoListLoaded(torneos));
    } catch (e) {
      emit(TorneoError(e.toString()));
    }
  }

  Future<void> _onDetailRequested(
    TorneoDetailRequested event,
    Emitter<TorneoState> emit,
  ) async {
    emit(TorneoLoading());
    try {
      
      final results = await Future.wait([
        _torneoService.getTorneo(event.idTorneo),
        _dashboardService.getTablaPosiciones(event.idTorneo),
        _partidoService.getPartidos(idTorneo: event.idTorneo),
        _dashboardService.getGoleadores(event.idTorneo),
      ]);

      emit(TorneoDetailLoaded(
        torneo: results[0] as Torneo,
        tabla: results[1] as List<Clasificacion>,
        partidos: results[2] as List<Partido>,
        goleadores: results[3] as List<EstadisticaJugador>,
      ));
    } catch (e) {
      emit(TorneoError(e.toString()));
    }
  }
}
