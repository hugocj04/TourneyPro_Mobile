import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tourneypro/features/matches/ui/match_card.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/fixture_service.dart';
import 'package:flutter_tourneypro/core/services/jugador_service.dart';
import 'package:flutter_tourneypro/core/services/inscripcion_service.dart';
import 'package:flutter_tourneypro/features/tournaments/bloc/torneo_bloc.dart';
import 'package:flutter_tourneypro/features/matches/ui/match_detail_page.dart';

class TournamentDetailPage extends StatelessWidget {
  final int tournamentId;
  final String tournamentName;
  
  final int? currentUserId;
  
  final Usuario? currentUser;

  const TournamentDetailPage({
    super.key,
    required this.tournamentId,
    required this.tournamentName,
    this.currentUserId,
    this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TorneoBloc()..add(TorneoDetailRequested(tournamentId)),
      child: _TournamentDetailView(
        tournamentName: tournamentName,
        currentUserId: currentUserId ?? currentUser?.idUsuario,
        currentUser: currentUser,
      ),
    );
  }
}

class _TournamentDetailView extends StatefulWidget {
  final String tournamentName;
  final int? currentUserId;
  final Usuario? currentUser;
  const _TournamentDetailView({
    required this.tournamentName,
    this.currentUserId,
    this.currentUser,
  });

  @override
  State<_TournamentDetailView> createState() => _TournamentDetailViewState();
}

class _TournamentDetailViewState extends State<_TournamentDetailView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TorneoBloc, TorneoState>(
      builder: (context, state) {
        if (state is TorneoLoading) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xFF2F5FED),
              foregroundColor: Colors.white,
              title: Text(widget.tournamentName,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            body: const Center(
              child: CircularProgressIndicator(color: Color(0xFF2F5FED)),
            ),
          );
        }
        if (state is TorneoError) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xFF2F5FED),
              foregroundColor: Colors.white,
              title: Text(widget.tournamentName),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message,
                      style: const TextStyle(color: Color(0xFF8391A1))),
                ],
              ),
            ),
          );
        }
        if (state is TorneoDetailLoaded) {
          return _buildLoaded(state);
        }
        return const Scaffold(body: SizedBox.shrink());
      },
    );
  }

  Widget _buildLoaded(TorneoDetailLoaded state) {
    final t = state.torneo;
    final esOrganizador = widget.currentUserId != null &&
        widget.currentUserId == t.idUsuarioCreador;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      floatingActionButton: esOrganizador
          ? _FixtureFab(torneo: t)
          : null,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFF2F5FED),
            foregroundColor: Colors.white,
            title: Text(t.nombre,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  
                  if (t.imagenPortada != null)
                    Image.network(
                      t.imagenPortada!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF2F5FED),
                      ),
                    )
                  else
                    Container(color: const Color(0xFF2F5FED)),
                  
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                  
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _stat(Icons.group, '${state.tabla.length} Equipos'),
                          _stat(Icons.calendar_today, _formatDate(t.fechaInicio)),
                          if (t.ubicacion != null)
                            _stat(Icons.location_on, t.ubicacion!),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabDelegate(
              TabBar(
                controller: _tabController,
                indicatorColor: const Color(0xFF2F5FED),
                labelColor: const Color(0xFF2F5FED),
                unselectedLabelColor: const Color(0xFF8391A1),
                labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                tabs: const [
                  Tab(text: 'Info'),
                  Tab(text: 'Tabla'),
                  Tab(text: 'Partidos'),
                  Tab(text: 'Goleadores'),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _InfoTab(torneo: t, currentUser: widget.currentUser),
            _TablaTab(tabla: state.tabla),
            _PartidosTab(partidos: state.partidos),
            _GoleadoresTab(goleadores: state.goleadores),
          ],
        ),
      ),
    );
  }

  static String _formatDate(String raw) =>
      raw.length >= 10 ? raw.substring(0, 10) : raw;

  Widget _stat(IconData icon, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
                color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      );
}

class _InfoTab extends StatefulWidget {
  final Torneo torneo;
  final Usuario? currentUser;
  const _InfoTab({required this.torneo, this.currentUser});

  @override
  State<_InfoTab> createState() => _InfoTabState();
}

class _InfoTabState extends State<_InfoTab> {
  bool _inscribiendo = false;

  Future<void> _inscribir() async {
    setState(() => _inscribiendo = true);
    try {
      final jugadores = await JugadorService()
          .getJugadores(idUsuario: widget.currentUser!.idUsuario);
      if (jugadores.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No tienes un equipo asignado. Contacta con tu organizador.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
      final idEquipo = jugadores.first.idEquipo;
      await InscripcionService().inscribir(
        idTorneo: widget.torneo.idTorneo,
        idEquipo: idEquipo,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Solicitud de inscripción enviada correctamente.'),
            backgroundColor: Color(0xFF34C759),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al inscribirse: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _inscribiendo = false);
    }
  }

  static const Map<String, String> _estadoLabel = {
    'activo': 'En curso',
    'pendiente': 'Inscripciones',
    'finalizado': 'Finalizado',
    'cancelado': 'Cancelado',
  };

  static String _formatDate(String raw) =>
      raw.length >= 10 ? raw.substring(0, 10) : raw;

  @override
  Widget build(BuildContext context) {
    final t = widget.torneo;
    final tipoLabel = t.tipoFutbol
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() + w.substring(1) : w)
        .join(' ');
    final esJugador = widget.currentUser?.rol == 'jugador';
    final inscripcionAbierta = t.estado == 'pendiente';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _card('Información General', [
            _row(Icons.sports_soccer, 'Modalidad', tipoLabel),
            _row(Icons.workspace_premium, 'Categoria', t.categoria),
            _row(Icons.emoji_events, 'Formato', t.formato),
            _row(Icons.info_outline, 'Estado', _estadoLabel[t.estado] ?? t.estado),
          ]),
          const SizedBox(height: 16),
          _card('Fechas', [
            _row(Icons.calendar_today, 'Inicio', _formatDate(t.fechaInicio)),
            _row(Icons.event, 'Fin', _formatDate(t.fechaFin)),
          ]),
          if (t.maxEquipos != null ||
              t.precioInscripcion != null ||
              t.ubicacion != null) ...[
            const SizedBox(height: 16),
            _card('Inscripción', [
              if (t.maxEquipos != null)
                _row(Icons.group, 'Max equipos', '${t.maxEquipos}'),
              if (t.precioInscripcion != null)
                _row(Icons.attach_money, 'Precio', '${t.precioInscripcion} €'),
              if (t.ubicacion != null)
                _row(Icons.location_on, 'Ubicacion', t.ubicacion!),
            ]),
          ],
          if (esJugador && inscripcionAbierta) ...[            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _inscribiendo ? null : _inscribir,
                icon: _inscribiendo
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.how_to_reg),
                label: Text(
                  _inscribiendo ? 'Inscribiendo...' : 'Solicitar inscripción',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F5FED),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          if (t.descripcion != null) ...[
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Descripción',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E232C))),
                    const SizedBox(height: 12),
                    Text(
                      t.descripcion!,
                      style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF8391A1),
                          height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _card(String title, List<Widget> rows) => Card(

        elevation: 2,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E232C))),
              const SizedBox(height: 12),
              ...rows,
            ],
          ),
        ),
      );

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

class _TablaTab extends StatelessWidget {
  final List<Clasificacion> tabla;
  const _TablaTab({required this.tabla});

  @override
  Widget build(BuildContext context) {
    if (tabla.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.table_chart_outlined,
                size: 64, color: Color(0xFF8391A1)),
            SizedBox(height: 16),
            Text('Sin clasificacion todavia',
                style: TextStyle(color: Color(0xFF8391A1))),
          ],
        ),
      );
    }
    final sorted = [...tabla]
      ..sort((a, b) {
        final pts = b.puntos.compareTo(a.puntos);
        if (pts != 0) return pts;
        return b.diferenciaGoles.compareTo(a.diferenciaGoles);
      });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        elevation: 2,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFF2F5FED),
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: const Row(
                children: [
                  SizedBox(
                      width: 28,
                      child: Text('#',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12))),
                  Expanded(
                      child: Text('Equipo',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12))),
                  SizedBox(
                      width: 32,
                      child: Text('PTS',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12))),
                  SizedBox(
                      width: 26,
                      child: Text('PJ',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12))),
                  SizedBox(
                      width: 26,
                      child: Text('GF',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12))),
                  SizedBox(
                      width: 26,
                      child: Text('GC',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12))),
                ],
              ),
            ),
            ...sorted.asMap().entries.map((e) {
              final pos = e.key;
              final c = e.value;
              final teamName = c.equipo?.nombre ?? 'Equipo ${c.idEquipo}';
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: pos.isEven ? Colors.white : const Color(0xFFF5F7FA),
                  borderRadius: pos == sorted.length - 1
                      ? const BorderRadius.vertical(
                          bottom: Radius.circular(16))
                      : null,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: CircleAvatar(
                        radius: 11,
                        backgroundColor: pos < 3
                            ? const Color(0xFF34C759)
                            : const Color(0xFF8391A1),
                        child: Text('${pos + 1}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                    Expanded(
                      child: Text(teamName,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E232C)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                    SizedBox(
                        width: 32,
                        child: Text('${c.puntos}',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2F5FED)))),
                    SizedBox(
                        width: 26,
                        child: Text('${c.partidosJugados}',
                            style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF8391A1)))),
                    SizedBox(
                        width: 26,
                        child: Text('${c.golesFavor}',
                            style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF8391A1)))),
                    SizedBox(
                        width: 26,
                        child: Text('${c.golesContra}',
                            style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF8391A1)))),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _PartidosTab extends StatelessWidget {
  final List<Partido> partidos;
  const _PartidosTab({required this.partidos});

  static Color _color(String estado) {
    switch (estado) {
      case 'finalizado':
        return const Color(0xFF8391A1);
      case 'en_curso':
        return const Color(0xFF34C759);
      default:
        return const Color(0xFF2F5FED);
    }
  }

  static String _label(String estado) {
    switch (estado) {
      case 'finalizado':
        return 'Finalizado';
      case 'en_curso':
        return 'En curso';
      case 'programado':
        return 'Programado';
      case 'suspendido':
        return 'Suspendido';
      default:
        return estado;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (partidos.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sports_soccer_outlined,
                size: 64, color: Color(0xFF8391A1)),
            SizedBox(height: 16),
            Text('No hay partidos aun',
                style: TextStyle(color: Color(0xFF8391A1))),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: partidos.length,
      itemBuilder: (context, i) {
        final p = partidos[i];
        final local = p.equipoLocal?.nombre ?? 'Local';
        final visitante = p.equipoVisitante?.nombre ?? 'Visitante';
        final partes = p.fechaHora.split('T');
        final fecha = partes[0];
        final hora = partes.length > 1 ? partes[1].substring(0, 5) : '';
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
          status: _label(p.estado),
          statusColor: _color(p.estado),
          tournament: '',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MatchDetailPage(matchId: p.idPartido),
            ),
          ),
        );
      },
    );
  }
}

class _GoleadoresTab extends StatelessWidget {
  final List<EstadisticaJugador> goleadores;
  const _GoleadoresTab({required this.goleadores});

  @override
  Widget build(BuildContext context) {
    if (goleadores.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sports_soccer, size: 64, color: Color(0xFF8391A1)),
            SizedBox(height: 16),
            Text('Sin goles registrados',
                style: TextStyle(color: Color(0xFF8391A1))),
          ],
        ),
      );
    }
    final sorted = [...goleadores]
      ..sort((a, b) => b.goles.compareTo(a.goles));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sorted.length,
      itemBuilder: (context, i) {
        final g = sorted[i];
        final nombre =
            g.jugador?.usuario?.nombreCompleto ?? 'Jugador ${g.idJugador}';
        final equipo = g.jugador?.equipo?.nombre ?? '';
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: i < 3
                  ? const Color(0xFF2F5FED)
                  : const Color(0xFFE0E4E8),
              child: Text(
                '${i + 1}',
                style: TextStyle(
                    color:
                        i < 3 ? Colors.white : const Color(0xFF8391A1),
                    fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(nombre,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E232C))),
            subtitle: Text(equipo,
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF8391A1))),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.sports_soccer,
                    size: 18, color: Color(0xFF2F5FED)),
                const SizedBox(width: 4),
                Text(
                  '${g.goles}',
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E232C)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TabDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  const _TabDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
          BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Container(color: Colors.white, child: _tabBar);

  @override
  bool shouldRebuild(_TabDelegate old) => false;
}

class _FixtureFab extends StatefulWidget {
  final Torneo torneo;
  const _FixtureFab({required this.torneo});

  @override
  State<_FixtureFab> createState() => _FixtureFabState();
}

class _FixtureFabState extends State<_FixtureFab> {
  bool _loading = false;

  Future<void> _generar() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Generar fixture'),
        content: const Text(
          'Se generarán los partidos que falten según el formato del torneo. '
          'Los partidos ya existentes no se modificarán.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2F5FED),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Generar'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _loading = true);
    try {
      final result = await FixtureService().generarFixture(
        widget.torneo.idTorneo,
        widget.torneo.fechaInicio,
      );
      if (!mounted) return;

      final creados = result['partidos_creados'] as int? ?? 0;
      final mensaje = result['message'] as String? ?? 'Fixture procesado';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: creados > 0 ? const Color(0xFF4CAF50) : const Color(0xFFFF9800),
        ),
      );

      if (creados > 0) {
        context
            .read<TorneoBloc>()
            .add(TorneoDetailRequested(widget.torneo.idTorneo));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al generar fixture: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: _loading ? null : _generar,
      backgroundColor: const Color(0xFF2F5FED),
      foregroundColor: Colors.white,
      icon: _loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child:
                  CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            )
          : const Icon(Icons.auto_fix_high),
      label: const Text('Generar fixture'),
    );
  }
}
