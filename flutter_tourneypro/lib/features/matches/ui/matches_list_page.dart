import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tourneypro/features/matches/ui/match_card.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/features/matches/bloc/partido_bloc.dart';
import 'package:flutter_tourneypro/features/matches/ui/match_detail_page.dart';

class MatchesListPage extends StatelessWidget {
  final int? idEquipo;
  const MatchesListPage({super.key, this.idEquipo});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PartidoBloc()..add(PartidoListRequested(idEquipo: idEquipo)),
      child: _MatchesListView(idEquipo: idEquipo),
    );
  }
}

class _MatchesListView extends StatefulWidget {
  final int? idEquipo;
  const _MatchesListView({this.idEquipo});

  @override
  State<_MatchesListView> createState() => _MatchesListViewState();
}

class _MatchesListViewState extends State<_MatchesListView> {
  static const Map<String, String?> _filters = {
    'Todos': null,
    'Proximos': 'programado',
    'En curso': 'en_curso',
    'Finalizados': 'finalizado',
  };

  String _selected = 'Todos';

  void _reload() {
    final estado = _filters[_selected];
    context.read<PartidoBloc>().add(PartidoListRequested(estado: estado, idEquipo: widget.idEquipo));
  }

  void _applyFilter(String label) {
    setState(() => _selected = label);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F5FED),
        foregroundColor: Colors.white,
        title: const Text('Partidos',
            style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _filters.keys.map((label) {
                  final active = _selected == label;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(label),
                      selected: active,
                      onSelected: (_) => _applyFilter(label),
                      selectedColor:
                          const Color(0xFF2F5FED).withValues(alpha: 0.15),
                      checkmarkColor: const Color(0xFF2F5FED),
                      labelStyle: TextStyle(
                        color: active
                            ? const Color(0xFF2F5FED)
                            : const Color(0xFF8391A1),
                        fontWeight: active
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<PartidoBloc, PartidoState>(
        builder: (context, state) {
          if (state is PartidoLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2F5FED)),
            );
          }
          if (state is PartidoError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 64, color: Color(0xFF8391A1)),
                  const SizedBox(height: 16),
                  Text(state.message,
                      style: const TextStyle(color: Color(0xFF8391A1))),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2F5FED),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }
          if (state is PartidoListLoaded) {
            return _buildList(state.partidos);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildList(List<Partido> partidos) {
    if (partidos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sports_soccer_outlined,
                size: 64, color: Color(0xFF8391A1)),
            const SizedBox(height: 16),
            const Text('No hay partidos para este filtro',
                style: TextStyle(color: Color(0xFF8391A1))),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => _applyFilter('Todos'),
              icon: const Icon(Icons.refresh, color: Color(0xFF2F5FED)),
              label: const Text('Ver todos',
                  style: TextStyle(color: Color(0xFF2F5FED))),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async => _reload(),
      color: const Color(0xFF2F5FED),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: partidos.length,
        itemBuilder: (context, i) => _buildCard(context, partidos[i]),
      ),
    );
  }

  Widget _buildCard(BuildContext context, Partido p) {
    final local = p.equipoLocal?.nombre ?? 'Local';
    final visitante = p.equipoVisitante?.nombre ?? 'Visitante';
    final partes = p.fechaHora.split('T');
    final fecha = partes[0];
    final hora = partes.length > 1 ? partes[1].substring(0, 5) : '';

    Color statusColor;
    String statusLabel;
    switch (p.estado) {
      case 'finalizado':
        statusColor = const Color(0xFF8391A1);
        statusLabel = 'Finalizado';
        break;
      case 'en_curso':
        statusColor = const Color(0xFF34C759);
        statusLabel = 'En curso';
        break;
      case 'suspendido':
        statusColor = const Color(0xFFFF6B35);
        statusLabel = 'Suspendido';
        break;
      default:
        statusColor = const Color(0xFF2F5FED);
        statusLabel = 'Programado';
    }

    return MatchCard(
      homeTeam: local,
      awayTeam: visitante,
      homeLogoUrl: p.equipoLocal?.logo,
      awayLogoUrl: p.equipoVisitante?.logo,
      homeScore: p.resultadoLocal?.toString(),
      awayScore: p.resultadoVisitante?.toString(),
      date: fecha,
      time: hora,
      location: p.lugar,
      status: statusLabel,
      statusColor: statusColor,
      tournament: '',
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MatchDetailPage(matchId: p.idPartido),
        ),
      ),
    );
  }
}
