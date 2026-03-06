import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/partido_service.dart';

part 'partido_event.dart';
part 'partido_state.dart';

class PartidoBloc extends Bloc<PartidoEvent, PartidoState> {
  final PartidoService _partidoService;

  PartidoBloc({PartidoService? partidoService})
      : _partidoService = partidoService ?? PartidoService(),
        super(PartidoInitial()) {
    on<PartidoListRequested>(_onListRequested);
    on<PartidoDetailRequested>(_onDetailRequested);
  }

  Future<void> _onListRequested(
    PartidoListRequested event,
    Emitter<PartidoState> emit,
  ) async {
    emit(PartidoLoading());
    try {
      final partidos = await _partidoService.getPartidos(
        idTorneo: event.idTorneo,
        estado: event.estado,
        idEquipo: event.idEquipo,
      );
      emit(PartidoListLoaded(partidos));
    } catch (e) {
      emit(PartidoError(e.toString()));
    }
  }

  Future<void> _onDetailRequested(
    PartidoDetailRequested event,
    Emitter<PartidoState> emit,
  ) async {
    emit(PartidoLoading());
    try {
      final results = await Future.wait([
        _partidoService.getPartido(event.idPartido),
        _partidoService.getEventosByPartido(event.idPartido),
      ]);

      emit(PartidoDetailLoaded(
        partido: results[0] as Partido,
        eventos: results[1] as List<EventoPartido>,
      ));
    } catch (e) {
      emit(PartidoError(e.toString()));
    }
  }
}
