import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tourneypro/features/auth/ui/custom_text_field.dart';
import 'package:flutter_tourneypro/features/auth/ui/footer_text.dart';
import 'package:flutter_tourneypro/features/auth/ui/logo_header.dart';
import 'package:flutter_tourneypro/features/auth/ui/primary_button.dart';
import 'package:flutter_tourneypro/features/auth/ui/register_link.dart';
import 'package:flutter_tourneypro/features/auth/ui/remember_me_row.dart';
import 'package:flutter_tourneypro/core/utils/constants.dart';
import 'package:flutter_tourneypro/features/auth/bloc/auth_bloc.dart';
import 'package:flutter_tourneypro/features/dashboard/ui/dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa todos los campos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<AuthBloc>().add(
      AuthLoginRequested(email: email, password: password),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          
          if (state.user.rol == AppConstants.roleAdmin) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Esta app es para jugadores y organizadores. Accede desde la web de administración.',
                ),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 5),
              ),
            );
            
            context.read<AuthBloc>().add(AuthLogoutRequested());
            return;
          }
          
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => DashboardPage(user: state.user)),
          );
        } else if (state is AuthError) {
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;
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
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                  const LogoHeader(),
                  const SizedBox(height: 40),
                  Container(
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
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Iniciar Sesión',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E232C),
                        ),
                      ),
                      const SizedBox(height: 32),
                      CustomTextField(
                        label: 'Correo Electrónico',
                        hintText: 'usuario@ejemplo.com',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        controller: _emailController,
                      ),
                      const SizedBox(height: 24),
                      CustomTextField(
                        label: 'Contraseña',
                        hintText: '••••••••',
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                        controller: _passwordController,
                      ),
                      const SizedBox(height: 16),
                      const RememberMeRow(),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        text: 'Iniciar Sesión',
                        onPressed: isLoading ? null : _handleLogin,
                        isLoading: isLoading,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 1,
                              color: const Color(0xFFE8ECF4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const RegisterLink(),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const FooterText(),
              ],
            ),
          ),
        ),
      ),
    );
      },
    );
  }
}
