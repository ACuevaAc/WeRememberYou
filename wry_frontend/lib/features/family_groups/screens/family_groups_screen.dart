import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:wry_frontend/core/theme/app_colors.dart';
import 'package:wry_frontend/core/utils/app_snackbar.dart';
import 'package:wry_frontend/features/family_groups/models/family_group.dart';
import 'package:wry_frontend/features/family_groups/provider/active_patient_provider.dart';
import 'package:wry_frontend/features/family_groups/provider/family_groups_provider.dart';
import 'package:wry_frontend/features/family_groups/screens/create_patient_screen.dart';
import 'package:wry_frontend/features/family_groups/screens/join_group_screen.dart';
import 'package:wry_frontend/features/tasks/screens/patient_tasks_screen.dart';
import 'package:wry_frontend/presentation/widgets/active_badge.dart';
import 'package:wry_frontend/presentation/widgets/empty_state.dart';
import 'package:wry_frontend/presentation/widgets/loading_state.dart';

class FamilyGroupsScreen extends StatefulWidget {
  const FamilyGroupsScreen({super.key});

  @override
  State<FamilyGroupsScreen> createState() => _FamilyGroupsScreenState();
}

class _FamilyGroupsScreenState extends State<FamilyGroupsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FamilyGroupsProvider>().load();
    });
  }

  Future<void> _createPatient() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreatePatientScreen()),
    );
    if (!mounted) return;
    await context.read<FamilyGroupsProvider>().load();
  }

  Future<void> _joinGroup() async {
    final joined = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const JoinGroupScreen()),
    );
    if (joined == true && mounted) {
      await context.read<FamilyGroupsProvider>().load();
    }
  }

  void _select(FamilyGroup group) {
    context.read<ActivePatientProvider>().selectFromGroup(group);
    AppSnackBar.success(context, 'Paciente activo: ${group.patient.name}');
  }

  void _openTasks(FamilyGroup group) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PatientTasksScreen(
          groupId: group.id,
          patientId: group.patient.id,
          patientName: group.patient.name,
        ),
      ),
    );
  }

  void _showCode(FamilyGroup group) {
    final code = group.inviteCode;
    if (code == null) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('PIN para invitar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(data: code, size: 200),
            const SizedBox(height: 12),
            Text(
              code,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                letterSpacing: 6,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FamilyGroupsProvider>();
    final active = context.watch<ActivePatientProvider>().activePatient;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _joinGroup,
                  icon: const Icon(Icons.vpn_key_outlined),
                  label: const Text('Unirse con PIN'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _createPatient,
                  icon: const Icon(Icons.person_add_alt),
                  label: const Text('Nuevo paciente'),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _buildBody(provider, active?.groupId)),
      ],
    );
  }

  Widget _buildBody(FamilyGroupsProvider provider, int? activeGroupId) {
    if (provider.isLoading && provider.groups.isEmpty) {
      return const LoadingState();
    }

    if (provider.errorMessage != null && provider.groups.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(provider.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: provider.load,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.groups.isEmpty) {
      return const EmptyState(
        icon: Icons.family_restroom,
        message: 'Todavía no tienes pacientes. Crea uno o únete con un PIN.',
      );
    }

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: provider.groups.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final group = provider.groups[index];
          return _GroupCard(
            group: group,
            isActive: group.id == activeGroupId,
            onTap: () => _select(group),
            onOpenTasks: () => _openTasks(group),
            onShowCode: group.isOwner ? () => _showCode(group) : null,
          );
        },
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final FamilyGroup group;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onOpenTasks;
  final VoidCallback? onShowCode;

  const _GroupCard({
    required this.group,
    required this.isActive,
    required this.onTap,
    required this.onOpenTasks,
    this.onShowCode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive ? AppColors.primary : AppColors.border,
          width: isActive ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      group.patient.name,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (isActive) const ActiveBadge(isActive: true),
                ],
              ),
              const SizedBox(height: 4),
              Text(group.name, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(group.roleInGroup),
              const SizedBox(height: 8),
              Text(
                'Teléfono: ${group.patient.phone ?? 'Pendiente mirar si mostrar tlfn o no'}',
              ),
              Text(
                'Notas: ${group.patient.medicalNotes ?? 'Aqui igual mejor no sobrecargar'}',
              ),
              const SizedBox(height: 4),
              Wrap(
                children: [
                  TextButton.icon(
                    onPressed: onOpenTasks,
                    icon: const Icon(Icons.assignment_outlined),
                    label: const Text('Tareas'),
                  ),
                  if (onShowCode != null)
                    TextButton.icon(
                      onPressed: onShowCode,
                      icon: const Icon(Icons.qr_code),
                      label: const Text('PIN / QR'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
