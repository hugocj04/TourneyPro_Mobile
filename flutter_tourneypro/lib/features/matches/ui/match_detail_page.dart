import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/features/matches/bloc/partido_bloc.dart';

class MatchDetailPage extends StatelessWidget {
  final int matchId;

  const MatchDetailPage({super.key, required this.matchId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PartidoBloc()..add(PartidoDetailRequested(matchId)),
      child: const _MatchDetailView(),
    );
  }
}

class _MatchDetailView extends StatelessWidget {
  const _MatchDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PartidoBloc, PartidoState>(
      builder: (context, state) {
        if (state is PartidoLoading) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xFF2F5FED),
              foregroundColor: Colors.white,
              title: const Text('Detalle del Partido'),
            ),
            body: const Center(
              child: CircularProgressIndicator(color: Color(0xFF2F5FED)),
            ),
          );
        }
        if (state is PartidoError) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xFF2F5FED),
              foregroundColor: Colors.white,
              title: const Text('Detalle del Partido'),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 64, color: Color(0xFF8391A1)),
                  const SizedBox(height: 16),
                  Text(state.message,
                      style: const TextStyle(color: Color(0xFF8391A1))),
                ],
              ),
            ),
          );
        }
        if (state is PartidoDetailLoaded) {
          return _buildLoaded(context, state);
        }
        return const Scaffold(body: SizedBox.shrink());
      },
    );
  }

  Widget _buildLoaded(BuildContext context, PartidoDetailLoaded state) {
    final p = state.partido;
    final eventos = state.eventos;
    final local = p.equipoLocal?.nombre ?? 'Local';
    final visitante = p.equipoVisitante?.nombre ?? 'Visitante';
    final partes = p.fechaHora.split('T');
    final fecha = partes[0];
    final hora = partes.length > 1 ? partes[1].substring(0, 5) : '';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F5FED),
        foregroundColor: Colors.white,
        title: Text('$local vs $visitante',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _ScoreHeader(
              partido: p,
              local: local,
              visitante: visitante,
              fecha: fecha,
              hora: hora,
            ),
            if (eventos.isNotEmpty) ...[
              const SizedBox(height: 16),
              _EventosSection(
                eventos: eventos,
                localId: p.idEquipoLocal,
              ),
            ],
            const SizedBox(height: 16),
            _InfoSection(partido: p),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ScoreHeader extends StatelessWidget {
  final Partido partido;
  final String local;
  final String visitante;
  final String fecha;
  final String hora;

  const _ScoreHeader({
    required this.partido,
    required this.local,
    required this.visitante,
    required this.fecha,
    required this.hora,
  });

  @override
  Widget build(BuildContext context) {
    final p = partido;
    final hasScore =
        p.resultadoLocal != null && p.resultadoVisitante != null;

    String statusLabel;
    Color statusColor;
    switch (p.estado) {
      case 'finalizado':
        statusLabel = 'Finalizado';
        statusColor = const Color(0xFF8391A1);
        break;
      case 'en_curso':
        statusLabel = 'En curso';
        statusColor = const Color(0xFF34C759);
        break;
      case 'suspendido':
        statusLabel = 'Suspendido';
        statusColor = const Color(0xFFFF6B35);
        break;
      default:
        statusLabel = 'Programado';
        statusColor = const Color(0xFF2F5FED);
    }

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2F5FED), Color(0xFF5B8DEE)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusColor),
            ),
            child: Text(statusLabel,
                style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: Text(local,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ),
              if (hasScore)
                Text(
                  '${p.resultadoLocal} - ${p.resultadoVisitante}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4),
                )
              else
                const Text('vs',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 28,
                        fontWeight: FontWeight.bold)),
              Expanded(
                child: Text(visitante,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.calendar_today,
                  size: 14, color: Colors.white70),
              const SizedBox(width: 6),
              Text(fecha,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 13)),
              if (hora.isNotEmpty) ...[
                const SizedBox(width: 16),
                const Icon(Icons.access_time,
                    size: 14, color: Colors.white70),
                const SizedBox(width: 6),
                Text(hora,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13)),
              ],
              const SizedBox(width: 16),
              const Icon(Icons.location_on,
                  size: 14, color: Colors.white70),
              const SizedBox(width: 4),
              Flexible(
                child: Text(p.lugar,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EventosSection extends StatelessWidget {
  final List<EventoPartido> eventos;
  final int? localId;

  const _EventosSection({required this.eventos, this.localId});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Eventos',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E232C))),
              const SizedBox(height: 12),
              ...eventos.asMap().entries.map((e) {
                return _EventItem(
                  evento: e.value,
                  localId: localId,
                  isLast: e.key == eventos.length - 1,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventItem extends StatelessWidget {
  final EventoPartido evento;
  final int? localId;
  final bool isLast;

  const _EventItem({
    required this.evento,
    this.localId,
    required this.isLast,
  });

  static _iconAndColor(String tipo) {
    switch (tipo) {
      case 'gol':
        return (Icons.sports_soccer, const Color(0xFF34C759));
      default:
        return (Icons.circle, const Color(0xFF8391A1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _iconAndColor(evento.tipoEvento);
    final nombre = evento.jugador?.usuario?.nombreCompleto ??
        'Jugador ${evento.idJugador}';
    final esLocal = localId != null &&
        evento.jugador?.idEquipo == localId;

    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 12,
                  color: isLast
                      ? Colors.transparent
                      : const Color(0xFFE0E4E8),
                ),
                Container(
                  width: 2,
                  height: 12,
                  color: isLast
                      ? Colors.transparent
                      : const Color(0xFFE0E4E8),
                ),
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nombre,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Color(0xFF1E232C))),
                  Text(
                    '${evento.tipoEvento.replaceAll('_', ' ')} '
                    '${esLocal ? '(Local)' : '(Visitante)'}',
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF8391A1)),
                  ),
                ],
              ),
            ),
          ),
          Text(
            '${evento.minuto ?? ''}\' ',
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E232C)),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final Partido partido;
  const _InfoSection({required this.partido});

  @override
  Widget build(BuildContext context) {
    final p = partido;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Informacion del Partido',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E232C))),
              const SizedBox(height: 12),
              _row(Icons.location_on, 'Lugar', p.lugar),
              _row(Icons.info_outline, 'Estado', p.estado),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF2F5FED)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 14, color: Color(0xFF8391A1))),
            ),
            Text(value,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E232C))),
          ],
        ),
      );
}
