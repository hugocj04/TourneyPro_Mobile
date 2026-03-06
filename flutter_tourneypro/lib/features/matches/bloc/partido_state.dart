part of 'partido_bloc.dart';

abstract class PartidoState {}

class PartidoInitial extends PartidoState {}

class PartidoLoading extends PartidoState {}

class PartidoListLoaded extends PartidoState {
  final List<Partido> partidos;
  PartidoListLoaded(this.partidos);
}

class PartidoDetailLoaded extends PartidoState {
  final Partido partido;
  final List<EventoPartido> eventos;

  PartidoDetailLoaded({required this.partido, required this.eventos});
}

class PartidoError extends PartidoState {
  final String message;
  PartidoError(this.message);
}
