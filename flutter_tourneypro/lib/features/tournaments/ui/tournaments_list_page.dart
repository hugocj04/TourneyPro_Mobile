import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tourneypro/features/tournaments/ui/tournament_list_item.dart';
import 'package:flutter_tourneypro/features/tournaments/ui/empty_state.dart';
import 'package:flutter_tourneypro/core/utils/constants.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/features/tournaments/bloc/torneo_bloc.dart';
import 'package:flutter_tourneypro/features/tournaments/ui/gestion_inscripciones_page.dart';
import 'package:flutter_tourneypro/features/tournaments/ui/torneo_form_page.dart';
import 'package:flutter_tourneypro/features/tournaments/ui/tournament_detail_page.dart';

class TournamentsListPage extends StatelessWidget {
  final Usuario? user;

  final bool soloMios;

  const TournamentsListPage({
    super.key,
    this.user,
    this.soloMios = false,
  });

  bool get _esOrganizador =>
      user != null && user!.rol == AppConstants.roleOrganizador;

  @override
  Widget build(BuildContext context) {
    final idCreador =
        (_esOrganizador && soloMios) ? user!.idUsuario : null;

    return BlocProvider(
      create: (_) => TorneoBloc()
        ..add(TorneoListRequested(idUsuarioCreador: idCreador)),
      child: _TournamentsListView(
        user: user,
        soloMios: soloMios && _esOrganizador,
      ),
    );
  }
}

class _TournamentsListView extends StatefulWidget {
  final Usuario? user;
  final bool soloMios;

  const _TournamentsListView({this.user, required this.soloMios});

  @override
  State<_TournamentsListView> createState() => _TournamentsListViewState();
}

class _TournamentsListViewState extends State<_TournamentsListView> {
  String _selectedFilter = 'Todos';
  final TextEditingController _searchController = TextEditingController();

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
      case 'cancelado':
        return const Color(0xFFFF3B30);
      default:
        return const Color(0xFF2F5FED);
    }
  }

  List<Torneo> _applyFilters(List<Torneo> all) {
    var list = all;
    if (_selectedFilter != 'Todos') {
      final apiEstado = _estadoLabel.entries
          .firstWhere(
            (e) => e.value == _selectedFilter,
            orElse: () => const MapEntry('', ''),
          )
          .key;
      if (apiEstado.isNotEmpty) {
        list = list.where((t) => t.estado == apiEstado).toList();
      }
    }
    if (_searchController.text.isNotEmpty) {
      list = list
          .where((t) => t.nombre
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()))
          .toList();
    }
    return list;
  }

  void _reload() {
    final idCreador =
        widget.soloMios ? widget.user?.idUsuario : null;
    context
        .read<TorneoBloc>()
        .add(TorneoListRequested(idUsuarioCreador: idCreador));
  }

  Future<void> _abrirFormulario(BuildContext ctx, {Torneo? torneo}) async {
    final result = await Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => TorneoFormPage(
          torneo: torneo,
          idUsuarioCreador: widget.user!.idUsuario,
        ),
      ),
    );
    if (result != null) _reload();
  }

  Future<void> _gestionarInscripciones(BuildContext ctx, Torneo torneo) async {
    await Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => GestionInscripcionesPage(torneo: torneo),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titulo = widget.soloMios ? 'Mis Torneos' : 'Torneos';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F5FED),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
          if (widget.soloMios)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Crear torneo',
              onPressed: () => _abrirFormulario(context),
            ),
        ],
      ),
      body: Column(
        children: [
          
          Container(
            color: const Color(0xFF2F5FED),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar torneos...',
                hintStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white),
                        onPressed: () =>
                            setState(() => _searchController.clear()),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white24,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Todos'),
                  const SizedBox(width: 8),
                  _buildFilterChip('En curso'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Inscripciones'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Finalizado'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Cancelado'),
                ],
              ),
            ),
          ),

          Expanded(
            child: BlocBuilder<TorneoBloc, TorneoState>(
              builder: (context, state) {
                if (state is TorneoLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF2F5FED)),
                  );
                }
                if (state is TorneoError) {
                  return EmptyState(
                    icon: Icons.error_outline,
                    title: 'Error al cargar torneos',
                    message: state.message,
                  );
                }
                if (state is TorneoListLoaded) {
                  final torneos = _applyFilters(state.torneos);
                  if (torneos.isEmpty) {
                    return EmptyState(
                      icon: Icons.emoji_events_outlined,
                      title: widget.soloMios
                          ? 'Aún no tienes torneos'
                          : 'No hay torneos',
                      message: widget.soloMios
                          ? 'Crea tu primer torneo con el botón +'
                          : 'No hay torneos disponibles en este momento',
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => _reload(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: torneos.length,
                      itemBuilder: (context, index) {
                        final t = torneos[index];
                        final label = _estadoLabel[t.estado] ?? t.estado;
                        final tipoLabel = t.tipoFutbol
                            .replaceAll('_', ' ')
                            .split(' ')
                            .map((w) => w.isNotEmpty
                                ? w[0].toUpperCase() + w.substring(1)
                                : w)
                            .join(' ');

                        Widget? acciones;
                        if (widget.soloMios) {
                          acciones = Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _gestionarInscripciones(context, t),
                                  icon: const Icon(Icons.people_alt,
                                      size: 16),
                                  label: const Text('Inscripciones'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        const Color(0xFF2F5FED),
                                    side: const BorderSide(
                                        color: Color(0xFF2F5FED)),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 6),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    color: Color(0xFF2F5FED)),
                                tooltip: 'Editar torneo',
                                onPressed: () =>
                                    _abrirFormulario(context, torneo: t),
                              ),
                            ],
                          );
                        }

                        return TournamentListItem(
                          name: t.nombre,
                          sport: tipoLabel,
                          category: t.categoria,
                          teams: t.maxEquipos ?? 0,
                          status: label,
                          statusColor: _estadoColor(t.estado),
                          startDate: t.fechaInicio,
                          imageUrl: t.imagenPortada,
                          bottomActions: acciones,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TournamentDetailPage(
                                  tournamentId: t.idTorneo,
                                  tournamentName: t.nombre,
                                  currentUserId: widget.user?.idUsuario,
                                  currentUser: widget.user,
                                ),
                              ),
                            ).then((_) {
                              if (widget.soloMios) _reload();
                            });
                          },
                        );
                      },
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: widget.soloMios
          ? FloatingActionButton.extended(
              onPressed: () => _abrirFormulario(context),
              backgroundColor: const Color(0xFF2F5FED),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Nuevo torneo',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedFilter = label),
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFF2F5FED),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF1E232C),
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      showCheckmark: false,
      side: BorderSide(
        color: isSelected
            ? const Color(0xFF2F5FED)
            : const Color(0xFFE0E4E8),
      ),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20)),
    );
  }
}
