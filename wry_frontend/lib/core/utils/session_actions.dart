import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/presentation/screens/welcome/welcome_screen.dart';
import 'package:wry_frontend/providers/auth_provider.dart';
import 'package:wry_frontend/providers/user_provider.dart';

Future<void> logoutCurrentUser(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres cerrar la sesión actual?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      );
    },
  );

  if (confirmed != true || !context.mounted) return;

  final auth = context.read<AuthProvider>();
  final users = context.read<UserProvider>();

  await auth.logout();
  users.clear();

  if (!context.mounted) return;

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
    (route) => false,
  );
}
