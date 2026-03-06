import 'package:flutter/material.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/estadistica_service.dart';

class MisEstadisticasPage extends StatefulWidget {
  final int idJugador;
  const MisEstadisticasPage({super.key, required this.idJugador});

  @override
  State<MisEstadisticasPage> createState() => _MisEstadisticasPageState();
}

class _MisEstadisticasPageState extends State<MisEstadisticasPage> {
  late Future<List<EstadisticaJugador>> _estadisticasFuture;

  @override
  void initState() {
    super.initState();
    _estadisticasFuture =
        EstadisticaService().getEstadisticas(idJugador: widget.idJugador);
  }

  Map<int, _TorneoStats> _agrupar(List<EstadisticaJugador> lista) {
    final map = <int, _TorneoStats>{};
    for (final e in lista) {
      final id = e.idTorneo;
      map.putIfAbsent(id, () => _TorneoStats(idTorneo: id));
      map[id]!.goles += e.goles;
      map[id]!.partidosJugados += e.partidosJugados;
      map[id]!.torneoNombre ??= e.torneo?.nombre;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F5FED),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Mis Estadísticas',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
      ),
      body: FutureBuilder<List<EstadisticaJugador>>(
        future: _estadisticasFuture,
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
                  Text('Error:\n${snap.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF8391A1))),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {
                      _estadisticasFuture = EstadisticaService()
                          .getEstadisticas(idJugador: widget.idJugador);
                    }),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F5FED)),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          final stats = snap.data ?? [];
          if (stats.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart, size: 64, color: Color(0xFF8391A1)),
                  SizedBox(height: 12),
                  Text('Aún no tienes estadísticas registradas',
                      style: TextStyle(
                          color: Color(0xFF8391A1), fontSize: 15)),
                ],
              ),
            );
          }

          final agrupadas = _agrupar(stats);
          final torneos = agrupadas.values.toList();
          
          final totalGoles =
              torneos.fold<int>(0, (s, t) => s + t.goles);
          final totalPartidos =
              torneos.fold<int>(0, (s, t) => s + t.partidosJugados);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                
                _GlobalCard(
                  partidos: totalPartidos,
                  goles: totalGoles,
                ),
                const SizedBox(height: 20),
                const Text('Por torneo',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E232C))),
                const SizedBox(height: 10),
                ...torneos.map((t) => _TorneoCard(stats: t)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TorneoStats {
  final int idTorneo;
  String? torneoNombre;
  int goles = 0;
  int partidosJugados = 0;
  _TorneoStats({required this.idTorneo});
}

class _GlobalCard extends StatelessWidget {
  final int partidos, goles;
  const _GlobalCard(
      {required this.partidos,
      required this.goles});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2F5FED), Color(0xFF5B8DEE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text('Totales',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatBubble(value: partidos, label: 'Partidos'),
              _StatBubble(value: goles, label: 'Goles'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBubble extends StatelessWidget {
  final int value;
  final String label;
  const _StatBubble({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$value',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

class _TorneoCard extends StatelessWidget {
  final _TorneoStats stats;
  const _TorneoCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              stats.torneoNombre ?? 'Torneo ${stats.idTorneo}',
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MiniStat(
                    icon: Icons.sports_soccer,
                    value: stats.goles,
                    label: 'Goles',
                    color: const Color(0xFF2F5FED)),
                _MiniStat(
                    icon: Icons.sports,
                    value: stats.partidosJugados,
                    label: 'Partidos',
                    color: const Color(0xFFFF9800)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;
  final Color color;
  const _MiniStat(
      {required this.icon,
      required this.value,
      required this.label,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text('$value',
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label,
            style:
                const TextStyle(color: Color(0xFF8391A1), fontSize: 10)),
      ],
    );
  }
}
