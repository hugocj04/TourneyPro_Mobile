part of 'partido_bloc.dart';

abstract class PartidoEvent {}

class PartidoListRequested extends PartidoEvent {
  final int? idTorneo;
  final String? estado;
  final int? idEquipo;

  PartidoListRequested({this.idTorneo, this.estado, this.idEquipo});
}

class PartidoDetailRequested extends PartidoEvent {
  final int idPartido;
  PartidoDetailRequested(this.idPartido);
}
