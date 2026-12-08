import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/utils/session_actions.dart';
import 'package:wry_frontend/presentation/widgets/dashboard_scaffold.dart';
import 'package:wry_frontend/presentation/widgets/profile_view.dart';
import 'package:wry_frontend/providers/auth_provider.dart';

class CaregiverDashboardScreen extends StatefulWidget {
  const CaregiverDashboardScreen({super.key});

  @override
  State<CaregiverDashboardScreen> createState() =>
      _CaregiverDashboardScreenState();
}

class _CaregiverDashboardScreenState extends State<CaregiverDashboardScreen> {
  int _index = 0;

  static const _tabs = [
    DashboardTab(icon: Icons.home_outlined, label: 'Inicio'),
    DashboardTab(icon: Icons.forum_outlined, label: 'Consultas'),
    DashboardTab(icon: Icons.people_outline, label: 'Pacientes'),
    DashboardTab(icon: Icons.person_outline, label: 'Perfil'),
  ];

  void _select(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final pages = [
      _CaregiverHomePage(
        name: user?.name ?? 'Cuidador',
        onOpenConsultations: () => _select(1),
        onOpenPatients: () => _select(2),
        onOpenProfile: () => _select(3),
      ),
      const _ConsultationsPage(),
      const _PatientsPage(),
      ProfileView(user: user),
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

class _CaregiverHomePage extends StatelessWidget {
  final String name;
  final VoidCallback onOpenConsultations;
  final VoidCallback onOpenPatients;
  final VoidCallback onOpenProfile;

  const _CaregiverHomePage({
    required this.name,
    required this.onOpenConsultations,
    required this.onOpenPatients,
    required this.onOpenProfile,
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
        Text(
          'Funciones principales:',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Pacientes'),
            subtitle: const Text('Consulta las personas a tu cargo.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenPatients,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.forum_outlined),
            title: const Text('Consultas'),
            subtitle: const Text('Revisa el seguimiento de tus pacientes.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenConsultations,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Mi perfil'),
            subtitle: const Text('Consulta los datos de tu cuenta.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenProfile,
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
        'No hay consultas disponibles.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}

class _PatientsPage extends StatelessWidget {
  const _PatientsPage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No hay pacientes vinculados.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
