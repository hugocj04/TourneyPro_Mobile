import 'package:flutter/material.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/torneo_service.dart';

class TorneoFormPage extends StatefulWidget {
  final Torneo? torneo; 
  final int idUsuarioCreador;

  const TorneoFormPage({
    super.key,
    this.torneo,
    required this.idUsuarioCreador,
  });

  @override
  State<TorneoFormPage> createState() => _TorneoFormPageState();
}

class _TorneoFormPageState extends State<TorneoFormPage> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  late TextEditingController _nombreCtrl;
  late TextEditingController _descripcionCtrl;
  late TextEditingController _ubicacionCtrl;
  late TextEditingController _imagenCtrl;
  late TextEditingController _maxEquiposCtrl;
  late TextEditingController _precioCtrl;

  String _tipoFutbol = 'futbol_11';
  String _categoria = 'senior';
  String _formato = 'liga';

  DateTime? _fechaInicio;
  DateTime? _fechaFin;

  bool get _editando => widget.torneo != null;

  @override
  void initState() {
    super.initState();
    final t = widget.torneo;
    _nombreCtrl = TextEditingController(text: t?.nombre ?? '');
    _descripcionCtrl = TextEditingController(text: t?.descripcion ?? '');
    _ubicacionCtrl = TextEditingController(text: t?.ubicacion ?? '');
    _imagenCtrl = TextEditingController(text: t?.imagenPortada ?? '');
    _maxEquiposCtrl =
        TextEditingController(text: t?.maxEquipos?.toString() ?? '');
    _precioCtrl =
        TextEditingController(text: t?.precioInscripcion ?? '');
    if (t != null) {
      _tipoFutbol = _norm(t.tipoFutbol);
      _categoria = _norm(t.categoria);
      _formato = _norm(t.formato);
      _fechaInicio = DateTime.tryParse(t.fechaInicio);
      _fechaFin = DateTime.tryParse(t.fechaFin);
    }
  }

  static String _norm(String v) {
    const acc = {
      'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u',
      'Á': 'a', 'É': 'e', 'Í': 'i', 'Ó': 'o', 'Ú': 'u',
    };
    final base = v.toLowerCase().split('').map((c) => acc[c] ?? c).join('');
    
    return base.replaceAll(RegExp(r'[\s+]+'), '_').replaceAll(RegExp(r'_+'), '_').replaceAll(RegExp(r'^_|_$'), '');
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    _ubicacionCtrl.dispose();
    _imagenCtrl.dispose();
    _maxEquiposCtrl.dispose();
    _precioCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha({required bool inicio}) async {
    final inicial = inicio ? _fechaInicio : _fechaFin;
    final picked = await showDatePicker(
      context: context,
      initialDate: inicial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (inicio) {
          _fechaInicio = picked;
        } else {
          _fechaFin = picked;
        }
      });
    }
  }

  String _formatFecha(DateTime? d) {
    if (d == null) return 'Seleccionar fecha';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fechaInicio == null || _fechaFin == null) {
      setState(() => _error = 'Debes seleccionar las fechas de inicio y fin');
      return;
    }
    if (_fechaFin!.isBefore(_fechaInicio!)) {
      setState(() => _error = 'La fecha de fin debe ser posterior a la de inicio');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final body = {
        'nombre': _nombreCtrl.text.trim(),
        'descripcion': _descripcionCtrl.text.trim().isEmpty
            ? null
            : _descripcionCtrl.text.trim(),
        'ubicacion': _ubicacionCtrl.text.trim().isEmpty
            ? null
            : _ubicacionCtrl.text.trim(),
        'imagenPortada': _imagenCtrl.text.trim().isEmpty
            ? null
            : _imagenCtrl.text.trim(),
        'tipoFutbol': _tipoFutbol,
        'categoria': _categoria,
        'formato': _formato,
        'fechaInicio':
            '${_fechaInicio!.year}-${_fechaInicio!.month.toString().padLeft(2, '0')}-${_fechaInicio!.day.toString().padLeft(2, '0')}',
        'fechaFin':
            '${_fechaFin!.year}-${_fechaFin!.month.toString().padLeft(2, '0')}-${_fechaFin!.day.toString().padLeft(2, '0')}',
        'maxEquipos': _maxEquiposCtrl.text.trim().isEmpty
            ? null
            : int.tryParse(_maxEquiposCtrl.text.trim()),
        'precioInscripcion': _precioCtrl.text.trim().isEmpty
            ? null
            : _precioCtrl.text.trim(),
        'idUsuarioCreador': widget.idUsuarioCreador,
      };

      Torneo result;
      if (_editando) {
        result = await TorneoService()
            .actualizarTorneo(widget.torneo!.idTorneo, body);
      } else {
        result = await TorneoService().crearTorneo(body);
      }

      if (mounted) Navigator.pop(context, result);
    } catch (e) {
      setState(() => _error = 'Error al guardar: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _eliminar() async {
    if (!_editando) return;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar torneo'),
        content: Text(
            '¿Seguro que quieres eliminar "${widget.torneo!.nombre}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmado != true) return;

    setState(() => _loading = true);
    try {
      await TorneoService().eliminarTorneo(widget.torneo!.idTorneo);
      if (mounted) Navigator.pop(context, 'deleted');
    } catch (e) {
      setState(() => _error = 'Error al eliminar: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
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
        title: Text(
          _editando ? 'Editar Torneo' : 'Crear Torneo',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        actions: [
          if (_editando)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Eliminar torneo',
              onPressed: _loading ? null : _eliminar,
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child:
                  CircularProgressIndicator(color: Color(0xFF2F5FED)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_error != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Text(_error!,
                            style: TextStyle(color: Colors.red.shade700)),
                      ),
                      const SizedBox(height: 16),
                    ],

                    _SectionLabel('Información básica'),
                    const SizedBox(height: 10),
                    _campo(
                      controller: _nombreCtrl,
                      label: 'Nombre del torneo',
                      icon: Icons.emoji_events,
                      validar: (v) => v == null || v.trim().isEmpty
                          ? 'El nombre es obligatorio'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _campo(
                      controller: _descripcionCtrl,
                      label: 'Descripción (opcional)',
                      icon: Icons.description,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    _campo(
                      controller: _ubicacionCtrl,
                      label: 'Ubicación (opcional)',
                      icon: Icons.location_on,
                    ),
                    const SizedBox(height: 12),
                    _campo(
                      controller: _imagenCtrl,
                      label: 'URL imagen portada (opcional)',
                      icon: Icons.image,
                    ),
                    const SizedBox(height: 20),

                    _SectionLabel('Tipo de competición'),
                    const SizedBox(height: 10),
                    _dropdown(
                      label: 'Modalidad',
                      value: _tipoFutbol,
                      items: const {
                        'futbol_11': 'Fútbol 11',
                        'futbol_7': 'Fútbol 7',
                        'futbol_5': 'Fútbol 5',
                      },
                      onChanged: (v) => setState(() => _tipoFutbol = v!),
                    ),
                    const SizedBox(height: 12),
                    _dropdown(
                      label: 'Categoría',
                      value: _categoria,
                      items: const {
                        'senior': 'Sénior',
                        'sub23': 'Sub-23',
                        'juvenil': 'Juvenil',
                        'cadete': 'Cadete',
                        'infantil': 'Infantil',
                        'benjamin': 'Benjamín',
                        'alevin': 'Alevín',
                        'femenino': 'Femenino',
                        'mixto': 'Mixto',
                      },
                      onChanged: (v) => setState(() => _categoria = v!),
                    ),
                    const SizedBox(height: 12),
                    _dropdown(
                      label: 'Formato',
                      value: _formato,
                      items: const {
                        'liga': 'Liga',
                        'copa': 'Copa',
                        'eliminatoria': 'Eliminatoria',
                        'grupos_eliminatoria':
                            'Grupos + Eliminatoria',
                      },
                      onChanged: (v) => setState(() => _formato = v!),
                    ),
                    const SizedBox(height: 20),

                    _SectionLabel('Fechas'),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                        child: _DateButton(
                          label: 'Fecha inicio',
                          value: _formatFecha(_fechaInicio),
                          onTap: () =>
                              _seleccionarFecha(inicio: true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DateButton(
                          label: 'Fecha fin',
                          value: _formatFecha(_fechaFin),
                          onTap: () =>
                              _seleccionarFecha(inicio: false),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 20),

                    _SectionLabel('Inscripción'),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                        child: _campo(
                          controller: _maxEquiposCtrl,
                          label: 'Máx. equipos',
                          icon: Icons.group,
                          keyboardType: TextInputType.number,
                          validar: (v) {
                            if (v != null &&
                                v.isNotEmpty &&
                                int.tryParse(v) == null) {
                              return 'Número inválido';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _campo(
                          controller: _precioCtrl,
                          label: 'Precio (€)',
                          icon: Icons.euro,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                                  decimal: true),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _guardar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2F5FED),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(
                          _editando
                              ? 'Guardar cambios'
                              : 'Crear torneo',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _campo({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validar,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validar,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF2F5FED)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE8ECF4))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFF2F5FED), width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Colors.red)),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required Map<String, String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE8ECF4))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFF2F5FED), width: 2)),
      ),
      items: items.entries
          .map((e) =>
              DropdownMenuItem(value: e.key, child: Text(e.value)))
          .toList(),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2F5FED),
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  const _DateButton(
      {required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8ECF4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF8391A1))),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.calendar_today,
                  size: 16, color: Color(0xFF2F5FED)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: value == 'Seleccionar fecha'
                        ? const Color(0xFF8391A1)
                        : const Color(0xFF1E232C),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
