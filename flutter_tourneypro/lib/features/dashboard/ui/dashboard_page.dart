import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tourneypro/features/dashboard/ui/stats_card.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/dashboard_service.dart';
import 'package:flutter_tourneypro/core/services/torneo_service.dart';
import 'package:flutter_tourneypro/core/utils/constants.dart';
import 'package:flutter_tourneypro/features/auth/bloc/auth_bloc.dart';
import 'package:flutter_tourneypro/features/auth/ui/login_page.dart';
import 'package:flutter_tourneypro/features/tournaments/ui/torneo_form_page.dart';
import 'package:flutter_tourneypro/features/tournaments/ui/tournaments_list_page.dart';
import 'package:flutter_tourneypro/features/matches/ui/matches_list_page.dart';
import 'package:flutter_tourneypro/core/services/jugador_service.dart';
import 'package:flutter_tourneypro/core/services/partido_service.dart';
import 'package:flutter_tourneypro/features/perfil/ui/mi_equipo_page.dart';
import 'package:flutter_tourneypro/features/perfil/ui/mis_torneos_page.dart';
import 'package:flutter_tourneypro/features/perfil/ui/mis_estadisticas_page.dart';
import 'package:flutter_tourneypro/features/perfil/ui/editar_perfil_page.dart';

class DashboardPage extends StatefulWidget {
  final Usuario user;
  const DashboardPage({super.key, required this.user});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;
  late Usuario _currentUser;
  int? _idEquipo;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    if (_currentUser.rol == AppConstants.roleJugador) {
      _loadJugadorEquipo();
    }
  }

  Future<void> _loadJugadorEquipo() async {
    try {
      final jugadores = await JugadorService().getJugadores(idUsuario: _currentUser.idUsuario);
      if (jugadores.isNotEmpty && mounted) {
        setState(() => _idEquipo = jugadores.first.idEquipo);
      }
    } catch (_) {}
  }

  void _onUserUpdated(Usuario updated) {
    setState(() => _currentUser = updated);
  }

  Widget _profileNavIcon(Usuario usuario, {bool active = false}) {
    final foto = usuario.fotoPerfil;
    if (foto != null && foto.isNotEmpty) {
      final ImageProvider img = foto.startsWith('http')
          ? NetworkImage(foto)
          : FileImage(File(foto));
      return CircleAvatar(
        radius: 13,
        backgroundImage: img,
      );
    }
    return Icon(
      Icons.person,
      color: active ? const Color(0xFF4CAF50) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = _currentUser;

    final List<Widget> pages;
    final List<BottomNavigationBarItem> navItems;

    final profileIcon = _profileNavIcon(usuario);
    final profileIconActive = _profileNavIcon(usuario, active: true);

    if (usuario.rol == AppConstants.roleOrganizador) {
      pages = [
        _HomePage(user: usuario),
        TournamentsListPage(key: const ValueKey('mis_torneos'), user: usuario, soloMios: true),
        TournamentsListPage(key: const ValueKey('explorar'), user: usuario),
        _ProfilePage(user: usuario, onUserUpdated: _onUserUpdated),
      ];
      navItems = [
        const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        const BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: 'Mis Torneos'),
        const BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Explorar'),
        BottomNavigationBarItem(icon: profileIcon, activeIcon: profileIconActive, label: 'Perfil'),
      ];
    } else {
      pages = [
        _HomePage(user: usuario),
        TournamentsListPage(user: usuario),
        MatchesListPage(idEquipo: _idEquipo),
        _ProfilePage(user: usuario, onUserUpdated: _onUserUpdated),
      ];
      navItems = [
        const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        const BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: 'Torneos'),
        const BottomNavigationBarItem(icon: Icon(Icons.sports_soccer), label: 'Partidos'),
        BottomNavigationBarItem(icon: profileIcon, activeIcon: profileIconActive, label: 'Perfil'),
      ];
    }
    
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginPage()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        body: pages[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF2F5FED),
          unselectedItemColor: const Color(0xFF8391A1),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: navItems,
        ),
      ),
    );
  }
}

class _HomePage extends StatefulWidget {
  final Usuario user;
  const _HomePage({required this.user});

  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  Future<List<Jugador>>? _jugadorFuture;
  Future<List<Torneo>>? _misTorneosFuture;
  late final Future<Map<String, dynamic>> _resumenFuture;

  @override
  void initState() {
    super.initState();
    _resumenFuture = DashboardService().getResumenMovil();
    if (widget.user.rol == AppConstants.roleOrganizador) {
      _misTorneosFuture = TorneoService()
          .getTorneos(idUsuarioCreador: widget.user.idUsuario);
    } else {
      _jugadorFuture =
          JugadorService().getJugadores(idUsuario: widget.user.idUsuario);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esOrganizador =
        widget.user.rol == AppConstants.roleOrganizador;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F5FED),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'TourneyPro',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (value) {
              if (value == 'logout') {
                context.read<AuthBloc>().add(AuthLogoutRequested());
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Cerrar Sesión',
                        style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: esOrganizador
          ? _buildOrganizadorBody()
          : _buildJugadorBody(),
    );
  }

  Widget _buildOrganizadorBody() {
    return FutureBuilder<List<Torneo>>(
      future: _misTorneosFuture,
      builder: (context, snap) {
        final torneos = snap.data ?? [];
        final activos =
            torneos.where((t) => t.estado == 'activo').length;
        final pendientes =
            torneos.where((t) => t.estado == 'pendiente').length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hola, ${widget.user.nombre}',
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E232C)),
              ),
              const SizedBox(height: 6),
              const Text('Panel de Organizador',
                  style: TextStyle(
                      fontSize: 16, color: Color(0xFF8391A1))),
              const SizedBox(height: 24),

              if (snap.connectionState != ConnectionState.waiting) ...[
                Row(children: [
                  Expanded(
                    child: StatsCard(
                      icon: Icons.emoji_events,
                      title: 'Mis Torneos',
                      value: torneos.length.toString(),
                      color: const Color(0xFF2F5FED),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatsCard(
                      icon: Icons.play_circle,
                      title: 'En curso',
                      value: activos.toString(),
                      color: const Color(0xFF34C759),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: StatsCard(
                      icon: Icons.pending_actions,
                      title: 'Inscripciones',
                      value: pendientes.toString(),
                      color: const Color(0xFFFF9500),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FutureBuilder<Map<String, dynamic>>(
                      future: _resumenFuture,
                      builder: (context, s) => StatsCard(
                        icon: Icons.group,
                        title: 'Jugadores',
                        value: s.data?['total_jugadores']?.toString() ?? '—',
                        color: const Color(0xFF5B8DEE),
                      ),
                    ),
                  ),
                ]),
              ] else
                const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF2F5FED))),
              const SizedBox(height: 28),

              const Text('Accesos rápidos',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E232C))),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: _QuickAccessCard(
                    icon: Icons.add_circle_outline,
                    label: 'Crear Torneo',
                    color: const Color(0xFF2F5FED),
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TorneoFormPage(
                            idUsuarioCreador: widget.user.idUsuario,
                          ),
                        ),
                      );
                      if (result != null && mounted) {
                        setState(() {
                          _misTorneosFuture = TorneoService()
                              .getTorneos(
                                  idUsuarioCreador:
                                      widget.user.idUsuario);
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAccessCard(
                    icon: Icons.emoji_events,
                    label: 'Mis Torneos',
                    color: const Color(0xFF34C759),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TournamentsListPage(
                          user: widget.user,
                          soloMios: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 24),

              if (torneos.isNotEmpty) ...[
                const Text('Tus torneos recientes',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E232C))),
                const SizedBox(height: 12),
                ...torneos.take(3).map((t) => _TorneoResumenCard(
                    torneo: t)),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildJugadorBody() {
    return FutureBuilder<List<Jugador>>(
      future: _jugadorFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child:
                  CircularProgressIndicator(color: Color(0xFF2F5FED)));
        }
        final jugador =
            snap.data?.isNotEmpty == true ? snap.data!.first : null;
        return _HomeJugadorContent(user: widget.user, jugador: jugador);
      },
    );
  }
}

class _HomeJugadorContent extends StatefulWidget {
  final Usuario user;
  final Jugador? jugador;
  const _HomeJugadorContent({required this.user, required this.jugador});

  @override
  State<_HomeJugadorContent> createState() => _HomeJugadorContentState();
}

class _HomeJugadorContentState extends State<_HomeJugadorContent> {
  Future<List<Partido>>? _partidosFuture;

  @override
  void initState() {
    super.initState();
    final idEquipo = widget.jugador?.idEquipo;
    if (idEquipo != null) {
      _partidosFuture = PartidoService().getPartidos(idEquipo: idEquipo);
    }
  }

  void _mostrarSinEquipo(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Aún no tienes un equipo asignado. Contacta con tu organizador.'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jugador = widget.jugador;
    final nombre = widget.user.nombre;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Text(
            'Hola, $nombre',
            style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E232C)),
          ),
          const SizedBox(height: 6),
          Text(
            jugador?.equipo?.nombre ?? 'Encuentra tu equipo',
            style:
                const TextStyle(fontSize: 16, color: Color(0xFF8391A1)),
          ),
          const SizedBox(height: 24),

          FutureBuilder<List<Partido>>(
            future: _partidosFuture ?? Future.value([]),
            builder: (context, snap) {
              final partidos = snap.data ?? [];
              final total = partidos.length.toString();
              final pendientes = partidos.where((p) => p.estado == 'programado').length.toString();
              final finalizados = partidos.where((p) => p.estado == 'finalizado').length.toString();
              final enCurso = partidos.where((p) => p.estado == 'en_curso').length.toString();
              return Column(
                children: [
                  Row(children: [
                    Expanded(
                        child: StatsCard(
                            icon: Icons.sports_soccer,
                            title: 'Partidos',
                            value: total,
                            color: const Color(0xFF2F5FED))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: StatsCard(
                            icon: Icons.pending_actions,
                            title: 'Por jugar',
                            value: pendientes,
                            color: const Color(0xFFFF9500))),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: StatsCard(
                            icon: Icons.check_circle,
                            title: 'Finalizados',
                            value: finalizados,
                            color: const Color(0xFF34C759))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: StatsCard(
                            icon: Icons.play_circle,
                            title: 'En curso',
                            value: enCurso,
                            color: const Color(0xFF5B8DEE))),
                  ]),
                ],
              );
            },
          ),
          const SizedBox(height: 28),

          const Text('Accesos rápidos',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E232C))),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: _QuickAccessCard(
                icon: Icons.shield,
                label: 'Mi Equipo',
                color: const Color(0xFF2F5FED),
                onTap: jugador != null
                    ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                MiEquipoPage(jugador: jugador)))
                    : () => _mostrarSinEquipo(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAccessCard(
                icon: Icons.emoji_events,
                label: 'Mis Torneos',
                color: const Color(0xFF34C759),
                onTap: jugador != null
                    ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => MisTorneosPage(
                                idEquipo: jugador.idEquipo)))
                    : () => _mostrarSinEquipo(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAccessCard(
                icon: Icons.bar_chart,
                label: 'Estadísticas',
                color: const Color(0xFFFF9500),
                onTap: jugador != null
                    ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => MisEstadisticasPage(
                                idJugador: jugador.idJugador)))
                    : () => _mostrarSinEquipo(context),
              ),
            ),
          ]),
          const SizedBox(height: 28),

          if (jugador != null && _partidosFuture != null) ...[
            const Text('Partidos del equipo',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E232C))),
            const SizedBox(height: 12),
            FutureBuilder<List<Partido>>(
              future: _partidosFuture,
              builder: (context, pSnap) {
                if (pSnap.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF2F5FED))),
                  );
                }
                if (pSnap.hasError) {
                  return Text('Error al cargar partidos',
                      style: TextStyle(color: Colors.red.shade300));
                }
                final todosPartidos = pSnap.data ?? [];
                final now = DateTime.now();
                final proximos = todosPartidos
                    .where((p) =>
                        p.estado == 'programado' &&
                        (DateTime.tryParse(p.fechaHora)?.isAfter(now) ??
                            false))
                    .take(2)
                    .toList();
                final finalizados = todosPartidos
                    .where((p) => p.estado == 'finalizado')
                    .toList();
                final ultimo =
                    finalizados.isNotEmpty ? finalizados.last : null;
                if (proximos.isEmpty && ultimo == null) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text('No hay partidos programados',
                          style: TextStyle(color: Color(0xFF8391A1))),
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (proximos.isNotEmpty) ...[
                      const Text('Próximos',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF8391A1))),
                      const SizedBox(height: 8),
                      ...proximos.map((p) => _PartidoHomeCard(
                          partido: p, idEquipo: jugador.idEquipo)),
                    ],
                    if (ultimo != null) ...[
                      const SizedBox(height: 16),
                      const Text('Último resultado',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF8391A1))),
                      const SizedBox(height: 8),
                      _PartidoHomeCard(
                          partido: ultimo, idEquipo: jugador.idEquipo),
                    ],
                  ],
                );
              },
            ),
          ],
          if (jugador == null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE8ECF4)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.group_add, size: 48, color: Color(0xFF8391A1)),
                  SizedBox(height: 10),
                  Text('Aún no tienes equipo asignado',
                      style: TextStyle(
                          color: Color(0xFF8391A1), fontSize: 15)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PartidoHomeCard extends StatelessWidget {
  final Partido partido;
  final int idEquipo;
  const _PartidoHomeCard(
      {required this.partido, required this.idEquipo});

  @override
  Widget build(BuildContext context) {
    final local = partido.equipoLocal;
    final visitante = partido.equipoVisitante;
    final esLocal = local?.idEquipo == idEquipo;
    final fechaParsed = DateTime.tryParse(partido.fechaHora);
    final fecha = fechaParsed != null
        ? '${fechaParsed.day}/${fechaParsed.month}/${fechaParsed.year}  '
            '${fechaParsed.hour.toString().padLeft(2, '0')}:'
            '${fechaParsed.minute.toString().padLeft(2, '0')}'
        : partido.fechaHora;

    Color statusColor;
    switch (partido.estado) {
      case 'finalizado':
        statusColor = const Color(0xFF8391A1);
        break;
      case 'en_curso':
        statusColor = const Color(0xFF34C759);
        break;
      default:
        statusColor = const Color(0xFF2F5FED);
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                _TeamMini(
                    nombre: local?.nombre,
                    logo: local?.logo,
                    highlight: esLocal),
                Expanded(
                  child: Column(
                    children: [
                      if (partido.estado == 'finalizado' &&
                          partido.resultadoLocal != null)
                        Text(
                            '${partido.resultadoLocal} - ${partido.resultadoVisitante}',
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold))
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('VS',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: statusColor)),
                        ),
                    ],
                  ),
                ),
                _TeamMini(
                    nombre: visitante?.nombre,
                    logo: visitante?.logo,
                    highlight: !esLocal),
              ],
            ),
            const SizedBox(height: 8),
            Text(fecha,
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF8391A1))),
            Text(partido.lugar,
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF8391A1))),
          ],
        ),
      ),
    );
  }
}

class _TeamMini extends StatelessWidget {
  final String? nombre;
  final String? logo;
  final bool highlight;
  const _TeamMini({this.nombre, this.logo, required this.highlight});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: highlight
                    ? const Color(0xFF2F5FED)
                    : const Color(0xFFE8ECF4),
                width: 2,
              ),
            ),
            clipBehavior: Clip.hardEdge,
            child: logo != null
                ? Image.network(logo!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.shield,
                        size: 22, color: Color(0xFF2F5FED)))
                : const Icon(Icons.shield,
                    size: 22, color: Color(0xFF2F5FED)),
          ),
          const SizedBox(height: 4),
          Text(
            nombre ?? 'Equipo',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight:
                  highlight ? FontWeight.bold : FontWeight.normal,
              color: highlight
                  ? const Color(0xFF1E232C)
                  : const Color(0xFF8391A1),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAccessCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E232C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfilePage extends StatefulWidget {
  final Usuario user;
  final void Function(Usuario) onUserUpdated;
  const _ProfilePage({required this.user, required this.onUserUpdated});

  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage> {
  Jugador? _jugador;

  @override
  void initState() {
    super.initState();
    if (widget.user.rol != AppConstants.roleOrganizador) {
      JugadorService()
          .getJugadores(idUsuario: widget.user.idUsuario)
          .then((list) {
        if (list.isNotEmpty && mounted) {
          setState(() => _jugador = list.first);
        }
      }).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F5FED),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Mi Perfil',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF2F5FED),
                    Color(0xFF5B8DEE),
                  ],
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    backgroundImage: user.fotoPerfil != null
                        ? (user.fotoPerfil!.startsWith('http')
                            ? NetworkImage(user.fotoPerfil!) as ImageProvider
                            : FileImage(File(user.fotoPerfil!)) as ImageProvider)
                        : null,
                    child: user.fotoPerfil == null
                        ? const Icon(Icons.person,
                            size: 50, color: Color(0xFF2F5FED))
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.nombreCompleto,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  if (_jugador != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_jugador!.equipo?.nombre ?? 'Sin equipo'}  ·  #${_jugador!.dorsal}  ·  ${_jugador!.posicion}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _ProfileOption(
                    icon: Icons.person,
                    title: 'Editar Perfil',
                    onTap: () async {
                      final updated = await Navigator.push<Usuario>(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                EditarPerfilPage(user: widget.user)),
                      );
                      if (updated != null && mounted) {
                        widget.onUserUpdated(updated);
                      }
                    },
                  ),
                  if (_jugador != null) ...[
                    _ProfileOption(
                      icon: Icons.shield,
                      title: 'Mi Equipo',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                MiEquipoPage(jugador: _jugador!)),
                      ),
                    ),
                    _ProfileOption(
                      icon: Icons.emoji_events,
                      title: 'Mis Torneos',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => MisTorneosPage(
                                idEquipo: _jugador!.idEquipo)),
                      ),
                    ),
                    _ProfileOption(
                      icon: Icons.bar_chart,
                      title: 'Mis Estadísticas',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => MisEstadisticasPage(
                                idJugador: _jugador!.idJugador)),
                      ),
                    ),
                  ],
                  _ProfileOption(
                    icon: Icons.settings,
                    title: 'Configuración',
                    onTap: () {},
                  ),
                  _ProfileOption(
                    icon: Icons.help,
                    title: 'Ayuda',
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),
                  _ProfileOption(
                    icon: Icons.logout,
                    title: 'Cerrar Sesión',
                    textColor: Colors.red,
                    onTap: () {
                      context.read<AuthBloc>().add(AuthLogoutRequested());
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? textColor;

  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.onTap,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: textColor ?? const Color(0xFF2F5FED),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: textColor ?? const Color(0xFF1E232C),
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: textColor ?? const Color(0xFF8391A1),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _TorneoResumenCard extends StatelessWidget {
  final Torneo torneo;
  const _TorneoResumenCard({required this.torneo});

  static const Map<String, String> _estadoLabel = {
    'activo': 'En curso',
    'pendiente': 'Inscripciones',
    'finalizado': 'Finalizado',
    'cancelado': 'Cancelado',
  };

  static Color _estadoColor(String estado) {
    switch (estado) {
      case 'activo':
        return const Color(0xFF34C759);
      case 'pendiente':
        return const Color(0xFFFF9500);
      case 'finalizado':
        return const Color(0xFF8391A1);
      default:
        return const Color(0xFFFF3B30);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _estadoColor(torneo.estado);
    final label = _estadoLabel[torneo.estado] ?? torneo.estado;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(children: [
        Container(
          width: 10,
          height: 10,
          decoration:
              BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(torneo.nombre,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E232C)),
              overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 8),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }
}
