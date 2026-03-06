
class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
}

class AuthResponse {
  final String token;
  final Usuario user;

  AuthResponse({required this.token, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        token: json['token'] as String,
        user: Usuario.fromJson(json['user'] as Map<String, dynamic>),
      );
}

class Usuario {
  final int idUsuario;
  final String nombre;
  final String? apellidos;
  final String? telefono;
  final String? fotoPerfil;
  final String email;
  final String rol; 
  final String? fechaRegistro;

  Usuario({
    required this.idUsuario,
    required this.nombre,
    this.apellidos,
    this.telefono,
    this.fotoPerfil,
    required this.email,
    required this.rol,
    this.fechaRegistro,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        idUsuario: json['idUsuario'] as int,
        nombre: json['nombre'] as String,
        apellidos: json['apellidos'] as String?,
        telefono: json['telefono'] as String?,
        fotoPerfil: json['foto_perfil'] as String?,
        email: json['email'] as String,
        rol: json['rol'] as String,
        fechaRegistro: json['fechaRegistro'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'idUsuario': idUsuario,
        'nombre': nombre,
        'apellidos': apellidos,
        'telefono': telefono,
        'foto_perfil': fotoPerfil,
        'email': email,
        'rol': rol,
        'fechaRegistro': fechaRegistro,
      };

  String get nombreCompleto =>
      apellidos != null ? '$nombre $apellidos' : nombre;
}

class Torneo {
  final int idTorneo;
  final String nombre;
  final String? descripcion;
  final String? ubicacion;
  final String? imagenPortada;
  final String categoria;
  final String formato;
  final String tipoFutbol; 
  final int? maxEquipos;
  final String? precioInscripcion;
  final String fechaInicio;
  final String fechaFin;
  final String estado; 
  final int idUsuarioCreador;

  Torneo({
    required this.idTorneo,
    required this.nombre,
    this.descripcion,
    this.ubicacion,
    this.imagenPortada,
    required this.categoria,
    required this.formato,
    required this.tipoFutbol,
    this.maxEquipos,
    this.precioInscripcion,
    required this.fechaInicio,
    required this.fechaFin,
    required this.estado,
    required this.idUsuarioCreador,
  });

  factory Torneo.fromJson(Map<String, dynamic> json) => Torneo(
        idTorneo: json['idTorneo'] as int,
        nombre: json['nombre'] as String,
        descripcion: json['descripcion'] as String?,
        ubicacion: json['ubicacion'] as String?,
        imagenPortada: json['imagenPortada'] as String?,
        categoria: json['categoria'] as String,
        formato: json['formato'] as String,
        tipoFutbol: json['tipoFutbol'] as String,
        maxEquipos: json['maxEquipos'] as int?,
        precioInscripcion: json['precioInscripcion'] as String?,
        fechaInicio: json['fechaInicio'] as String,
        fechaFin: json['fechaFin'] as String,
        estado: json['estado'] as String,
        idUsuarioCreador: json['idUsuarioCreador'] as int,
      );

  Map<String, dynamic> toJson() => {
        'idTorneo': idTorneo,
        'nombre': nombre,
        'descripcion': descripcion,
        'ubicacion': ubicacion,
        'imagenPortada': imagenPortada,
        'categoria': categoria,
        'formato': formato,
        'tipoFutbol': tipoFutbol,
        'maxEquipos': maxEquipos,
        'precioInscripcion': precioInscripcion,
        'fechaInicio': fechaInicio,
        'fechaFin': fechaFin,
        'estado': estado,
        'idUsuarioCreador': idUsuarioCreador,
      };
}

class Equipo {
  final int idEquipo;
  final String nombre;
  final String? logo;
  final String categoria;

  Equipo({
    required this.idEquipo,
    required this.nombre,
    this.logo,
    required this.categoria,
  });

  factory Equipo.fromJson(Map<String, dynamic> json) => Equipo(
        idEquipo: json['idEquipo'] as int,
        nombre: json['nombre'] as String,
        logo: json['logo'] as String?,
        categoria: json['categoria'] as String,
      );

  Map<String, dynamic> toJson() => {
        'idEquipo': idEquipo,
        'nombre': nombre,
        'logo': logo,
        'categoria': categoria,
      };
}

class Jugador {
  final int idJugador;
  final int dorsal;
  final String posicion;
  final int idUsuario;
  final int idEquipo;
  final Equipo? equipo;
  final Usuario? usuario;

  Jugador({
    required this.idJugador,
    required this.dorsal,
    required this.posicion,
    required this.idUsuario,
    required this.idEquipo,
    this.equipo,
    this.usuario,
  });

  factory Jugador.fromJson(Map<String, dynamic> json) => Jugador(
        idJugador: json['idJugador'] as int,
        dorsal: json['dorsal'] as int,
        posicion: json['posicion'] as String,
        idUsuario: json['idUsuario'] as int,
        idEquipo: json['idEquipo'] as int,
        equipo: json['equipo'] != null
            ? Equipo.fromJson(json['equipo'] as Map<String, dynamic>)
            : null,
        usuario: json['usuario'] != null
            ? Usuario.fromJson(json['usuario'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'idJugador': idJugador,
        'dorsal': dorsal,
        'posicion': posicion,
        'idUsuario': idUsuario,
        'idEquipo': idEquipo,
      };
}

class Partido {
  final int idPartido;
  final String fechaHora;
  final String lugar;
  final int? resultadoLocal;
  final int? resultadoVisitante;
  final String estado; 
  final int idTorneo;
  final int idEquipoLocal;
  final int idEquipoVisitante;
  final Equipo? equipoLocal;
  final Equipo? equipoVisitante;

  Partido({
    required this.idPartido,
    required this.fechaHora,
    required this.lugar,
    this.resultadoLocal,
    this.resultadoVisitante,
    required this.estado,
    required this.idTorneo,
    required this.idEquipoLocal,
    required this.idEquipoVisitante,
    this.equipoLocal,
    this.equipoVisitante,
  });

  factory Partido.fromJson(Map<String, dynamic> json) => Partido(
        idPartido: json['idPartido'] as int,
        fechaHora: json['fechaHora'] as String,
        lugar: json['lugar'] as String,
        resultadoLocal: json['resultadoLocal'] as int?,
        resultadoVisitante: json['resultadoVisitante'] as int?,
        estado: json['estado'] as String,
        idTorneo: json['idTorneo'] as int,
        idEquipoLocal: json['idEquipoLocal'] as int,
        idEquipoVisitante: json['idEquipoVisitante'] as int,
        equipoLocal: json['equipoLocal'] != null
            ? Equipo.fromJson(json['equipoLocal'] as Map<String, dynamic>)
            : null,
        equipoVisitante: json['equipoVisitante'] != null
            ? Equipo.fromJson(json['equipoVisitante'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'idPartido': idPartido,
        'fechaHora': fechaHora,
        'lugar': lugar,
        'resultadoLocal': resultadoLocal,
        'resultadoVisitante': resultadoVisitante,
        'estado': estado,
        'idTorneo': idTorneo,
        'idEquipoLocal': idEquipoLocal,
        'idEquipoVisitante': idEquipoVisitante,
      };

  bool get esFinalizado => estado == 'finalizado';
  bool get esProgramado => estado == 'programado';
  bool get estaEnCurso => estado == 'en_curso';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Partido &&
          runtimeType == other.runtimeType &&
          idPartido == other.idPartido;

  @override
  int get hashCode => idPartido.hashCode;
}

class Clasificacion {
  final int idClasificacion;
  final int puntos;
  final int partidosJugados;
  final int victorias;
  final int empates;
  final int derrotas;
  final int golesFavor;
  final int golesContra;
  final int idEquipo;
  final int idTorneo;
  final Equipo? equipo;

  Clasificacion({
    required this.idClasificacion,
    required this.puntos,
    required this.partidosJugados,
    required this.victorias,
    required this.empates,
    required this.derrotas,
    required this.golesFavor,
    required this.golesContra,
    required this.idEquipo,
    required this.idTorneo,
    this.equipo,
  });

  int get diferenciaGoles => golesFavor - golesContra;

  factory Clasificacion.fromJson(Map<String, dynamic> json) => Clasificacion(
        idClasificacion: json['idClasificacion'] as int,
        puntos: json['puntos'] as int,
        partidosJugados: json['partidosJugados'] as int,
        victorias: json['victorias'] as int,
        empates: json['empates'] as int,
        derrotas: json['derrotas'] as int,
        golesFavor: json['golesFavor'] as int,
        golesContra: json['golesContra'] as int,
        idEquipo: json['idEquipo'] as int,
        idTorneo: json['idTorneo'] as int,
        equipo: json['equipo'] != null
            ? Equipo.fromJson(json['equipo'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'idClasificacion': idClasificacion,
        'puntos': puntos,
        'partidosJugados': partidosJugados,
        'victorias': victorias,
        'empates': empates,
        'derrotas': derrotas,
        'golesFavor': golesFavor,
        'golesContra': golesContra,
        'idEquipo': idEquipo,
        'idTorneo': idTorneo,
      };
}

class InscripcionEquipo {
  final int idInscripcion;
  final int idTorneo;
  final int idEquipo;
  final String? fechaInscripcion;
  final String estado; 
  final String? montoAbonado;
  final Equipo? equipo;
  final Torneo? torneo;

  InscripcionEquipo({
    required this.idInscripcion,
    required this.idTorneo,
    required this.idEquipo,
    this.fechaInscripcion,
    required this.estado,
    this.montoAbonado,
    this.equipo,
    this.torneo,
  });

  factory InscripcionEquipo.fromJson(Map<String, dynamic> json) =>
      InscripcionEquipo(
        idInscripcion: json['idInscripcion'] as int,
        idTorneo: json['idTorneo'] as int,
        idEquipo: json['idEquipo'] as int,
        fechaInscripcion: json['fechaInscripcion'] as String?,
        estado: json['estado'] as String,
        montoAbonado: json['montoAbonado'] as String?,
        equipo: json['equipo'] != null
            ? Equipo.fromJson(json['equipo'] as Map<String, dynamic>)
            : null,
        torneo: json['torneo'] != null
            ? Torneo.fromJson(json['torneo'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'idInscripcion': idInscripcion,
        'idTorneo': idTorneo,
        'idEquipo': idEquipo,
        'fechaInscripcion': fechaInscripcion,
        'estado': estado,
        'montoAbonado': montoAbonado,
      };
}

class EventoPartido {
  final int idEvento;
  final int idPartido;
  final int? idJugador;
  final int? idEquipo;
  final String tipoEvento; 
  final int? minuto;
  final String? descripcion;
  final Jugador? jugador;
  final Equipo? equipo;

  EventoPartido({
    required this.idEvento,
    required this.idPartido,
    this.idJugador,
    this.idEquipo,
    required this.tipoEvento,
    this.minuto,
    this.descripcion,
    this.jugador,
    this.equipo,
  });

  factory EventoPartido.fromJson(Map<String, dynamic> json) => EventoPartido(
        idEvento: json['idEvento'] as int,
        idPartido: json['idPartido'] as int,
        idJugador: json['idJugador'] as int?,
        idEquipo: json['idEquipo'] as int?,
        tipoEvento: json['tipoEvento'] as String,
        minuto: json['minuto'] as int?,
        descripcion: json['descripcion'] as String?,
        jugador: json['jugador'] != null
            ? Jugador.fromJson(json['jugador'] as Map<String, dynamic>)
            : null,
        equipo: json['equipo'] != null
            ? Equipo.fromJson(json['equipo'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'idEvento': idEvento,
        'idPartido': idPartido,
        'idJugador': idJugador,
        'idEquipo': idEquipo,
        'tipoEvento': tipoEvento,
        'minuto': minuto,
        'descripcion': descripcion,
      };
}

class EstadisticaJugador {
  final int idEstadisticaJugador;
  final int idJugador;
  final int idTorneo;
  final int goles;
  final int partidosJugados;
  final Jugador? jugador;
  final Torneo? torneo;

  EstadisticaJugador({
    required this.idEstadisticaJugador,
    required this.idJugador,
    required this.idTorneo,
    required this.goles,
    required this.partidosJugados,
    this.jugador,
    this.torneo,
  });

  factory EstadisticaJugador.fromJson(Map<String, dynamic> json) =>
      EstadisticaJugador(
        idEstadisticaJugador: json['idEstadisticaJugador'] as int? ?? 0,
        idJugador: json['idJugador'] as int,
        idTorneo: json['idTorneo'] as int? ?? 0,
        goles: (json['goles'] as num?)?.toInt() ?? 0,
        partidosJugados: json['partidosJugados'] as int? ?? 0,
        jugador: json['jugador'] != null
            ? Jugador.fromJson(json['jugador'] as Map<String, dynamic>)
            : null,
        torneo: json['torneo'] != null
            ? Torneo.fromJson(json['torneo'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'idEstadisticaJugador': idEstadisticaJugador,
        'idJugador': idJugador,
        'idTorneo': idTorneo,
        'goles': goles,
        'partidosJugados': partidosJugados,
      };
}
