part of 'torneo_bloc.dart';

abstract class TorneoState {}

class TorneoInitial extends TorneoState {}

class TorneoLoading extends TorneoState {}

class TorneoListLoaded extends TorneoState {
  final List<Torneo> torneos;
  TorneoListLoaded(this.torneos);
}

class TorneoDetailLoaded extends TorneoState {
  final Torneo torneo;
  final List<Clasificacion> tabla;
  final List<Partido> partidos;
  final List<EstadisticaJugador> goleadores;

  TorneoDetailLoaded({
    required this.torneo,
    required this.tabla,
    required this.partidos,
    required this.goleadores,
  });
}

class TorneoError extends TorneoState {
  final String message;
  TorneoError(this.message);
}
