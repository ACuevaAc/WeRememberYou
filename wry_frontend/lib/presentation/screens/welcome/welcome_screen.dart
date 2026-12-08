import 'package:flutter/material.dart';
import 'package:wry_frontend/features/patient_link/screens/patient_link_screen.dart';
import 'package:wry_frontend/presentation/screens/login/login_screen.dart';
import 'package:wry_frontend/presentation/screens/register/register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch, 
                children: [
                  Image.asset(
                    'assets/imgs/logo.png',
                    height: 110,
                    fit: BoxFit.contain,
                    cacheWidth: (110 * MediaQuery.devicePixelRatioOf(context))
                        .round(),
                  ),
                  Image.asset(
                    'assets/imgs/cuidador-paciente.png',
                    height: 150,
                    fit: BoxFit.contain,
                    cacheWidth: (190 * MediaQuery.devicePixelRatioOf(context))
                        .round(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'WeRememberYou',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cuidar de quien cuida también merece ser cuidado.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: () => _open(context, const LoginScreen()),
                    child: const Text('Iniciar sesión'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => _open(context, const RegisterScreen()),
                    child: const Text('Crear cuenta'),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () =>
                        _open(context, const PatientLinkScreen()),
                    icon: const Icon(Icons.qr_code_2),
                    label: const Text('Vincular dispositivo del paciente'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
