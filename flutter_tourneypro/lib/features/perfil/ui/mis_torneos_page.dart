import 'package:flutter/material.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/inscripcion_service.dart';
import 'package:flutter_tourneypro/features/tournaments/ui/tournament_list_item.dart';
import 'package:flutter_tourneypro/features/tournaments/ui/tournament_detail_page.dart';

class MisTorneosPage extends StatefulWidget {
  final int idEquipo;
  const MisTorneosPage({super.key, required this.idEquipo});

  @override
  State<MisTorneosPage> createState() => _MisTorneosPageState();
}

class _MisTorneosPageState extends State<MisTorneosPage> {
  late Future<List<InscripcionEquipo>> _inscripcionesFuture;

  @override
  void initState() {
    super.initState();
    _inscripcionesFuture =
        InscripcionService().getInscripciones(idEquipo: widget.idEquipo);
  }

  Color _statusColor(String estado) {
    switch (estado) {
      case 'activo':
        return const Color(0xFF34C759);
      case 'finalizado':
        return const Color(0xFF8391A1);
      case 'cancelado':
        return const Color(0xFFF44336);
      default:
        return const Color(0xFFFF9500);
    }
  }

  String _statusLabel(String estado) {
    switch (estado) {
      case 'activo':
        return 'En curso';
      case 'finalizado':
        return 'Finalizado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return 'Inscripciones';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F5FED),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Mis Torneos',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
      ),
      body: FutureBuilder<List<InscripcionEquipo>>(
        future: _inscripcionesFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF2F5FED)));
          }
          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 64, color: Color(0xFF8391A1)),
                  const SizedBox(height: 12),
                  Text('Error al cargar torneos:\n${snap.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF8391A1))),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {
                      _inscripcionesFuture = InscripcionService()
                          .getInscripciones(idEquipo: widget.idEquipo);
                    }),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F5FED)),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          final inscripciones = snap.data ?? [];
          final conTorneo =
              inscripciones.where((i) => i.torneo != null).toList();
          if (conTorneo.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.emoji_events_outlined,
                      size: 64, color: Color(0xFF8391A1)),
                  SizedBox(height: 12),
                  Text('Tu equipo no está inscrito\nen ningún torneo',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Color(0xFF8391A1), fontSize: 15)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: conTorneo.length,
            itemBuilder: (ctx, i) {
              final torneo = conTorneo[i].torneo!;
              final statusColor = _statusColor(torneo.estado);
              final statusLabel = _statusLabel(torneo.estado);
              return TournamentListItem(
                name: torneo.nombre,
                sport: torneo.tipoFutbol.replaceAll('_', ' ').split(' ').map((w) => w.isNotEmpty ? w[0].toUpperCase() + w.substring(1) : w).join(' '),
                category: torneo.categoria,
                teams: torneo.maxEquipos ?? 0,
                status: statusLabel,
                statusColor: statusColor,
                startDate: torneo.fechaInicio,
                imageUrl: torneo.imagenPortada,
                onTap: () {
                  Navigator.push(
                    ctx,
                    MaterialPageRoute(
                      builder: (_) => TournamentDetailPage(
                        tournamentId: torneo.idTorneo,
                        tournamentName: torneo.nombre,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
