import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/utils/session_actions.dart';
import 'package:wry_frontend/features/tasks/screens/patient_tasks_view.dart';
import 'package:wry_frontend/presentation/widgets/dashboard_scaffold.dart';
import 'package:wry_frontend/presentation/widgets/profile_view.dart';
import 'package:wry_frontend/providers/auth_provider.dart';

class PatientDashboardScreen extends StatefulWidget {
  const PatientDashboardScreen({super.key});

  @override
  State<PatientDashboardScreen> createState() => _PatientDashboardScreenState();
}

class _PatientDashboardScreenState extends State<PatientDashboardScreen> {
  int _index = 0;

  static const _tabs = [
    DashboardTab(icon: Icons.home_outlined, label: 'Inicio'),
    DashboardTab(icon: Icons.assignment_outlined, label: 'Tareas'),
    DashboardTab(icon: Icons.photo_library_outlined, label: 'Recuerdos'),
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
      _PatientHomePage(
        name: user?.name ?? 'Paciente',
        onOpenTasks: () => _select(1),
        onOpenMemories: () => _select(2),
      ),
      const PatientTasksView(),
      const _MemoriesPage(),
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

class _PatientHomePage extends StatelessWidget {
  final String name;
  final VoidCallback onOpenTasks;
  final VoidCallback onOpenMemories;

  const _PatientHomePage({
    required this.name,
    required this.onOpenTasks,
    required this.onOpenMemories,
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
          'Espacio personal del paciente.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const Icon(Icons.assignment_outlined),
            title: const Text('Mis tareas'),
            subtitle: const Text('Mira y haz tus tareas del día.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenTasks,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Mis recuerdos'),
            subtitle: const Text('Consulta los recuerdos compartidos.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenMemories,
          ),
        ),
      ],
    );
  }
}

class _MemoriesPage extends StatelessWidget {
  const _MemoriesPage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No hay recuerdos disponibles.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
