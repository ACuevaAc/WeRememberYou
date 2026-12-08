import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/utils/session_actions.dart';
import 'package:wry_frontend/presentation/screens/admin/manage_users_screen.dart';
import 'package:wry_frontend/presentation/widgets/dashboard_scaffold.dart';
import 'package:wry_frontend/providers/auth_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _index = 0;

  static const _tabs = [
    DashboardTab(icon: Icons.dashboard_outlined, label: 'Panel'),
    DashboardTab(icon: Icons.forum_outlined, label: 'Consultas'),
    DashboardTab(icon: Icons.people_outline, label: 'Usuarios'),
  ];

  void _select(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final pages = [
      _AdminHomePage(
        name: user?.name ?? 'Administrador',
        onOpenUsers: () => _select(2),
        onOpenConsultations: () => _select(1),
      ),
      const _ConsultationsPage(),
      const ManageUsersScreen(),
    ];

    return DashboardScaffold(
      title: _tabs[_index].label,
      index: _index,
      tabs: _tabs,
      onIndexChanged: _select,
      onLogout: () => logoutCurrentUser(context),
      body: pages[_index],
    );
  }
}

class _AdminHomePage extends StatelessWidget {
  final String name;
  final VoidCallback onOpenUsers;
  final VoidCallback onOpenConsultations;

  const _AdminHomePage({
    required this.name,
    required this.onOpenUsers,
    required this.onOpenConsultations,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final firstName = name.trim().split(RegExp(r'\s+')).first;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Hola, $firstName', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text('Panel de administración.', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Usuarios'),
            subtitle: const Text('Gestiona cuidadores y pacientes.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenUsers,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.forum_outlined),
            title: const Text('Consultas'),
            subtitle: const Text('Revisa las consultas de la plataforma.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenConsultations,
          ),
        ),
      ],
    );
  }
}

class _ConsultationsPage extends StatelessWidget {
  const _ConsultationsPage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'RAG NO DISPONIBLE.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
