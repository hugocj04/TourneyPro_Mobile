import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_tourneypro/core/models/api_models.dart';
import 'package:flutter_tourneypro/core/services/api_service.dart';
import 'package:flutter_tourneypro/core/services/storage_service.dart';

class EditarPerfilPage extends StatefulWidget {
  final Usuario user;
  const EditarPerfilPage({super.key, required this.user});

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _telefonoCtrl;
  late TextEditingController _fotoCtrl;
  bool _loading = false;
  String? _error;
  String? _success;
  
  File? _localPhoto;

  @override
  void initState() {
    super.initState();
    _telefonoCtrl =
        TextEditingController(text: widget.user.telefono ?? '');
    _fotoCtrl =
        TextEditingController(text: widget.user.fotoPerfil ?? '');
  }

  @override
  void dispose() {
    _telefonoCtrl.dispose();
    _fotoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _localPhoto = File(picked.path);
        
        _fotoCtrl.clear();
      });
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: Color(0xFF2F5FED)),
              title: const Text('Elegir de la galería'),
              subtitle: const Text('Solo vista previa (no se sube al servidor)',
                  style: TextStyle(fontSize: 12, color: Color(0xFF8391A1))),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: Color(0xFF2F5FED)),
              title: const Text('Tomar una foto'),
              subtitle: const Text('Solo vista previa (no se sube al servidor)',
                  style: TextStyle(fontSize: 12, color: Color(0xFF8391A1))),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                'Para cambiar la foto de forma permanente, introduce una URL en el campo "Foto de perfil".',
                style: TextStyle(fontSize: 12, color: Color(0xFF8391A1)),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      
      final urlParaApi = _fotoCtrl.text.trim();

      await ApiService().put(
        'usuarios/${widget.user.idUsuario}',
        {
          'telefono': _telefonoCtrl.text.trim(),
          if (urlParaApi.isNotEmpty) 'foto_perfil': urlParaApi,
        },
      );
      setState(() => _success = 'Perfil actualizado correctamente');

      final fotoEfectiva = _localPhoto != null
          ? _localPhoto!.path
          : urlParaApi.isEmpty
              ? null
              : urlParaApi;

      final updatedUser = Usuario(
        idUsuario: widget.user.idUsuario,
        nombre: widget.user.nombre,
        apellidos: widget.user.apellidos,
        telefono: _telefonoCtrl.text.trim().isEmpty
            ? null
            : _telefonoCtrl.text.trim(),
        fotoPerfil: fotoEfectiva,
        email: widget.user.email,
        rol: widget.user.rol,
        fechaRegistro: widget.user.fechaRegistro,
      );
      
      if (_localPhoto == null) {
        await StorageService.saveUser(updatedUser);
      }
      await Future.delayed(const Duration(milliseconds: 900));
      if (mounted) Navigator.pop(context, updatedUser);
    } catch (e) {
      setState(() => _error = 'Error al guardar: $e');
    } finally {
      setState(() => _loading = false);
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
        title: const Text('Editar Perfil',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _showPickerOptions,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: const Color(0xFF2F5FED), width: 3),
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: _localPhoto != null
                              ? Image.file(_localPhoto!,
                                  fit: BoxFit.cover)
                              : (_fotoCtrl.text.isNotEmpty
                                  ? (_fotoCtrl.text.startsWith('http')
                                      ? Image.network(_fotoCtrl.text,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(Icons.person,
                                                  size: 50,
                                                  color: Color(0xFF2F5FED)))
                                      : Image.file(File(_fotoCtrl.text),
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(Icons.person,
                                                  size: 50,
                                                  color: Color(0xFF2F5FED))))
                                  : const Icon(Icons.person,
                                      size: 50, color: Color(0xFF2F5FED))),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Color(0xFF2F5FED),
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(6),
                            child: const Icon(Icons.camera_alt,
                                color: Colors.white, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.user.nombreCompleto,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(widget.user.email,
                      style: const TextStyle(
                          color: Color(0xFF8391A1), fontSize: 13)),
                  const SizedBox(height: 4),
                  TextButton.icon(
                    onPressed: _showPickerOptions,
                    icon: const Icon(Icons.edit, size: 14),
                    label: const Text('Cambiar foto',
                        style: TextStyle(fontSize: 13)),
                    style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF2F5FED)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Teléfono',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E232C))),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _telefonoCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: 'Ej: 612345678',
                      prefixIcon: const Icon(Icons.phone_outlined,
                          color: Color(0xFF8391A1)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFFE8ECF4), width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFF2F5FED), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('URL de foto de perfil (opcional)',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E232C))),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _fotoCtrl,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      hintText: 'https://...',
                      prefixIcon: const Icon(Icons.image_outlined,
                          color: Color(0xFF8391A1)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFFE8ECF4), width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFF2F5FED), width: 1.5),
                      ),
                    ),
                    onChanged: (_) => setState(() {}), 
                  ),

                  const SizedBox(height: 12),

                  if (_success != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFF4CAF50), width: 1),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle,
                              color: Color(0xFF4CAF50), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_success!,
                                style: const TextStyle(
                                    color: Color(0xFF4CAF50))),
                          ),
                        ],
                      ),
                    ),
                  if (_error != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF44336).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFFF44336), width: 1),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline,
                              color: Color(0xFFF44336), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_error!,
                                style: const TextStyle(
                                    color: Color(0xFFF44336))),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _guardar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F5FED),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5))
                          : const Text('Guardar cambios',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600)),
                    ),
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
