part of 'torneo_bloc.dart';

abstract class TorneoEvent {}

class TorneoListRequested extends TorneoEvent {
  final String? estado;
  final String? nombre;
  final int? idUsuarioCreador;

  TorneoListRequested({this.estado, this.nombre, this.idUsuarioCreador});
}

class TorneoDetailRequested extends TorneoEvent {
  final int idTorneo;
  TorneoDetailRequested(this.idTorneo);
}
