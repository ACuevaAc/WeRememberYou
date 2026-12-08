import 'package:flutter/material.dart';
import 'package:wry_frontend/models/user_model.dart';

class ProfileView extends StatelessWidget {
  final UserModel? user;

  const ProfileView({required this.user, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: CircleAvatar(radius: 32, child: Text(user?.initials ?? '?')),
        ),
        const SizedBox(height: 12),
        Text(
          user?.name ?? 'Usuario',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          user?.roleLabel ?? 'Usuario',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text('Correo electrónico'),
                subtitle: Text(user?.email ?? 'No registrado'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: const Text('Teléfono'),
                subtitle: Text(
                  user?.phone?.isNotEmpty == true
                      ? user!.phone!
                      : 'No registrado',
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Rol'),
                subtitle: Text(user?.roleLabel ?? 'Usuario'),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: const Text('Estado'),
                subtitle: Text(user?.isActive == true ? 'Activo' : 'Inactivo'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
