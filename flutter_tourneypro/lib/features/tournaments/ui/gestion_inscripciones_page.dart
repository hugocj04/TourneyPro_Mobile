import 'package:flutter/material.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/inscripcion_service.dart';

class GestionInscripcionesPage extends StatefulWidget {
  final Torneo torneo;

  const GestionInscripcionesPage({super.key, required this.torneo});

  @override
  State<GestionInscripcionesPage> createState() =>
      _GestionInscripcionesPageState();
}

class _GestionInscripcionesPageState extends State<GestionInscripcionesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<InscripcionEquipo>> _future;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _cargar();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _cargar() {
    setState(() {
      _future = InscripcionService()
          .getInscripciones(idTorneo: widget.torneo.idTorneo);
    });
  }

  Future<void> _cambiarEstado(InscripcionEquipo ins, String nuevoEstado) async {
    final accion = nuevoEstado == 'aceptada' ? 'aceptar' : 'rechazar';
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${nuevoEstado == 'aceptada' ? 'Aceptar' : 'Rechazar'} inscripción'),
        content: Text(
            '¿Seguro que quieres $accion la inscripción de "${ins.equipo?.nombre ?? 'Equipo #${ins.idEquipo}'}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(
                foregroundColor:
                    nuevoEstado == 'aceptada' ? Colors.green : Colors.red,
              ),
              child: Text(nuevoEstado == 'aceptada' ? 'Aceptar' : 'Rechazar')),
        ],
      ),
    );
    if (confirmado != true) return;

    try {
      await InscripcionService()
          .actualizarEstado(ins.idInscripcion, nuevoEstado);
      _cargar();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(nuevoEstado == 'aceptada'
              ? 'Inscripción aceptada'
              : 'Inscripción rechazada'),
          backgroundColor:
              nuevoEstado == 'aceptada' ? Colors.green : Colors.red,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ));
      }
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Inscripciones',
                style:
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            Text(widget.torneo.nombre,
                style: const TextStyle(
                    fontSize: 12, color: Colors.white70),
                overflow: TextOverflow.ellipsis),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'Pendientes'),
            Tab(text: 'Aceptadas'),
            Tab(text: 'Rechazadas'),
          ],
        ),
      ),
      body: FutureBuilder<List<InscripcionEquipo>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFF2F5FED)));
          }
          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 60, color: Colors.red),
                  const SizedBox(height: 12),
                  Text('Error: ${snap.error}',
                      style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                      onPressed: _cargar,
                      child: const Text('Reintentar')),
                ],
              ),
            );
          }

          final todas = snap.data ?? [];
          final pendientes =
              todas.where((i) => i.estado == 'pendiente').toList();
          final aprobadas = todas
              .where((i) => i.estado == 'aceptada')
              .toList();
          final rechazadas =
              todas.where((i) => i.estado == 'rechazada').toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _InscripcionesTab(
                inscripciones: pendientes,
                emptyMessage: 'No hay inscripciones pendientes',
                onRefresh: _cargar,
                mostrarAcciones: true,
                onAprobar: (i) => _cambiarEstado(i, 'aceptada'),
                onRechazar: (i) => _cambiarEstado(i, 'rechazada'),
              ),
              _InscripcionesTab(
                inscripciones: aprobadas,
                emptyMessage: 'No hay inscripciones aceptadas',
                onRefresh: _cargar,
                mostrarAcciones: false,
              ),
              _InscripcionesTab(
                inscripciones: rechazadas,
                emptyMessage: 'No hay inscripciones rechazadas',
                onRefresh: _cargar,
                mostrarAcciones: false,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InscripcionesTab extends StatelessWidget {
  final List<InscripcionEquipo> inscripciones;
  final String emptyMessage;
  final VoidCallback onRefresh;
  final bool mostrarAcciones;
  final void Function(InscripcionEquipo)? onAprobar;
  final void Function(InscripcionEquipo)? onRechazar;

  const _InscripcionesTab({
    required this.inscripciones,
    required this.emptyMessage,
    required this.onRefresh,
    required this.mostrarAcciones,
    this.onAprobar,
    this.onRechazar,
  });

  @override
  Widget build(BuildContext context) {
    if (inscripciones.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox_outlined,
                size: 64, color: Color(0xFF8391A1)),
            const SizedBox(height: 12),
            Text(emptyMessage,
                style: const TextStyle(
                    fontSize: 16, color: Color(0xFF8391A1))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: const Color(0xFF2F5FED),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: inscripciones.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final ins = inscripciones[i];
          final equipo = ins.equipo;
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFF5F7FA),
                          border: Border.all(
                              color: const Color(0xFFE8ECF4)),
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: equipo?.logo != null
                            ? Image.network(equipo!.logo!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.shield,
                                        color: Color(0xFF2F5FED)))
                            : const Icon(Icons.shield,
                                color: Color(0xFF2F5FED)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              equipo?.nombre ??
                                  'Equipo #${ins.idEquipo}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E232C),
                              ),
                            ),
                            if (ins.fechaInscripcion != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Solicitado: ${_formatFecha(ins.fechaInscripcion!)}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF8391A1)),
                              ),
                            ],
                          ],
                        ),
                      ),
                      _EstadoBadge(estado: ins.estado),
                    ],
                  ),
                  if (mostrarAcciones) ...[
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => onRechazar?.call(ins),
                          icon: const Icon(Icons.close,
                              size: 18, color: Colors.red),
                          label: const Text('Rechazar',
                              style: TextStyle(color: Colors.red)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => onAprobar?.call(ins),
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Aprobar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static String _formatFecha(String raw) {
    if (raw.length < 10) return raw;
    final p = raw.substring(0, 10).split('-');
    if (p.length != 3) return raw;
    return '${p[2]}/${p[1]}/${p[0]}';
  }
}

class _EstadoBadge extends StatelessWidget {
  final String estado;
  const _EstadoBadge({required this.estado});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (estado) {
      case 'pendiente':
        color = const Color(0xFFFF9500);
        label = 'Pendiente';
        break;
      case 'aceptada':
        color = Colors.green;
        label = 'Aceptada';
        break;
      case 'rechazada':
        color = Colors.red;
        label = 'Rechazada';
        break;
      default:
        color = const Color(0xFF8391A1);
        label = estado;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.bold)),
    );
  }
}
