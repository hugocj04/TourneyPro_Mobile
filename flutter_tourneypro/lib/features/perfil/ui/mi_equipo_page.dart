import 'package:flutter/material.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/jugador_service.dart';

class MiEquipoPage extends StatefulWidget {
  final Jugador jugador;
  const MiEquipoPage({super.key, required this.jugador});

  @override
  State<MiEquipoPage> createState() => _MiEquipoPageState();
}

class _MiEquipoPageState extends State<MiEquipoPage> {
  late Future<List<Jugador>> _companerosFuture;

  @override
  void initState() {
    super.initState();
    _companerosFuture = JugadorService()
        .getJugadores(idEquipo: widget.jugador.idEquipo);
  }

  @override
  Widget build(BuildContext context) {
    final equipo = widget.jugador.equipo;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2F5FED),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Mi Equipo',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
      ),
      body: Column(
        children: [
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF2F5FED), Color(0xFF5B8DEE)],
              ),
            ),
            child: Column(
              children: [
                
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: equipo?.logo != null
                      ? Image.network(equipo!.logo!, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                              Icons.shield, size: 45, color: Color(0xFF2F5FED)))
                      : const Icon(Icons.shield,
                          size: 45, color: Color(0xFF2F5FED)),
                ),
                const SizedBox(height: 12),
                Text(
                  equipo?.nombre ?? 'Mi Equipo',
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  equipo?.categoria ?? '',
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
                const SizedBox(height: 12),
                
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Dorsal #${widget.jugador.dorsal}  ·  ${widget.jugador.posicion}',
                    style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Jugador>>(
              future: _companerosFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF2F5FED)));
                }
                if (snap.hasError) {
                  return Center(
                      child: Text('Error: ${snap.error}',
                          style:
                              const TextStyle(color: Color(0xFF8391A1))));
                }
                final jugadores = snap.data ?? [];
                if (jugadores.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.group_off,
                            size: 64, color: Color(0xFF8391A1)),
                        SizedBox(height: 12),
                        Text('No hay jugadores en el equipo',
                            style: TextStyle(color: Color(0xFF8391A1))),
                      ],
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Text(
                        'Plantilla (${jugadores.length} jugadores)',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E232C)),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: jugadores.length,
                        itemBuilder: (ctx, i) =>
                            _JugadorTile(jugador: jugadores[i],
                                esYo: jugadores[i].idJugador ==
                                    widget.jugador.idJugador),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _JugadorTile extends StatelessWidget {
  final Jugador jugador;
  final bool esYo;
  const _JugadorTile({required this.jugador, required this.esYo});

  @override
  Widget build(BuildContext context) {
    final nombre = jugador.usuario?.nombreCompleto ?? 'Jugador ${jugador.idJugador}';
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: esYo
              ? const Color(0xFF2F5FED)
              : const Color(0xFFE8EEFF),
          child: Text(
            '#${jugador.dorsal}',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: esYo ? Colors.white : const Color(0xFF2F5FED),
                fontSize: 13),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(nombre,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            if (esYo)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF2F5FED).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Tú',
                    style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF2F5FED),
                        fontWeight: FontWeight.w600)),
              ),
          ],
        ),
        subtitle: Text(jugador.posicion,
            style: const TextStyle(color: Color(0xFF8391A1), fontSize: 13)),
      ),
    );
  }
}
