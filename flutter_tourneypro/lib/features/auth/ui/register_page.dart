import 'package:flutter/material.dart';
import 'package:flutter_tourneypro/core/services/auth_service.dart';
import 'package:flutter_tourneypro/features/auth/ui/primary_button.dart';
import 'package:flutter_tourneypro/features/dashboard/ui/dashboard_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nombreController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _rol = 'jugador';
  bool _loading = false;
  String? _error;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidosController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final nombre = _nombreController.text.trim();
    final apellidos = _apellidosController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (nombre.isEmpty || apellidos.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      setState(() => _error = 'Por favor completa todos los campos');
      return;
    }

    if (password != confirm) {
      setState(() => _error = 'Las contraseñas no coinciden');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await AuthService().register(
        nombre: nombre,
        apellidos: apellidos,
        email: email,
        password: password,
        rol: _rol,
      );

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => DashboardPage(user: response.user),
        ),
        (_) => false,
      );
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _compactField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF8391A1), fontSize: 14),
        prefixIcon: Icon(icon, color: const Color(0xFF8391A1), size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF7F8F9),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE8ECF4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2F5FED)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE8ECF4),
              Color(0xFF5B8DEE),
              Color(0xFF2F5FED),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(Icons.arrow_back, color: Color(0xFF1E232C)),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Crear Cuenta',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E232C),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    _compactField(_nombreController, 'Nombre', Icons.person_outline, keyboardType: TextInputType.name),
                    const SizedBox(height: 8),
                    _compactField(_apellidosController, 'Apellidos', Icons.person_outline, keyboardType: TextInputType.name),
                    const SizedBox(height: 8),
                    _compactField(_emailController, 'Correo electrónico', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 8),
                    _compactField(
                      _passwordController,
                      'Contraseña',
                      Icons.lock_outline,
                      obscure: !_showPassword,
                      suffix: GestureDetector(
                        onTap: () => setState(() => _showPassword = !_showPassword),
                        child: Icon(
                          _showPassword ? Icons.visibility : Icons.visibility_off,
                          color: const Color(0xFF8391A1),
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _compactField(
                      _confirmPasswordController,
                      'Confirmar contraseña',
                      Icons.lock_outline,
                      obscure: !_showConfirmPassword,
                      suffix: GestureDetector(
                        onTap: () => setState(() => _showConfirmPassword = !_showConfirmPassword),
                        child: Icon(
                          _showConfirmPassword ? Icons.visibility : Icons.visibility_off,
                          color: const Color(0xFF8391A1),
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      'Tipo de cuenta',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Color(0xFF1E232C),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: _RolOption(
                            label: 'Jugador',
                            icon: Icons.sports_soccer,
                            selected: _rol == 'jugador',
                            onTap: () => setState(() => _rol = 'jugador'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _RolOption(
                            label: 'Organizador',
                            icon: Icons.emoji_events,
                            selected: _rol == 'organizador',
                            onTap: () => setState(() => _rol = 'organizador'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (_error != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF44336).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFF44336), width: 1),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Color(0xFFF44336), size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_error!, style: const TextStyle(color: Color(0xFFF44336), fontSize: 13)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    PrimaryButton(
                      text: _loading ? 'Creando cuenta…' : 'Registrarse',
                      onPressed: _loading ? null : _handleRegister,
                    ),
                    const SizedBox(height: 10),

                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('¿Ya tienes una cuenta? ', style: TextStyle(fontSize: 13, color: Color(0xFF1E232C))),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text(
                              'Inicia Sesión',
                              style: TextStyle(fontSize: 13, color: Color(0xFF2F5FED), fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RolOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RolOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF2F5FED) : const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF2F5FED) : const Color(0xFFE8ECF4),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: selected ? Colors.white : const Color(0xFF8391A1),
                size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF1E232C),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
