import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/utils/app_snackbar.dart';
import 'package:wry_frontend/features/tasks/models/patient_task.dart';
import 'package:wry_frontend/features/tasks/provider/patient_tasks_provider.dart';
import 'package:wry_frontend/features/tasks/screens/create_task_screen.dart';
import 'package:wry_frontend/presentation/widgets/empty_state.dart';
import 'package:wry_frontend/presentation/widgets/loading_state.dart';
import 'package:wry_frontend/presentation/widgets/task_card.dart';

class PatientTasksScreen extends StatefulWidget {
  final int groupId;
  final int patientId;
  final String patientName;

  const PatientTasksScreen({
    super.key,
    required this.groupId,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<PatientTasksScreen> createState() => _PatientTasksScreenState();
}

class _PatientTasksScreenState extends State<PatientTasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<PatientTasksProvider>()
            .load(widget.groupId, widget.patientId);
      }
    });
  }

  Future<void> _openCreate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateTaskScreen(
          groupId: widget.groupId,
          patientId: widget.patientId,
          patientName: widget.patientName,
        ),
      ),
    );
    if (!mounted) return;
    await context
        .read<PatientTasksProvider>()
        .load(widget.groupId, widget.patientId);
  }

  Future<void> _delete(PatientTask task) async {
    final provider = context.read<PatientTasksProvider>();
    final ok = await provider.deleteTask(task.id);
    if (!mounted) return;
    if (ok) {
      AppSnackBar.success(context, 'Tarea eliminada.');
      return;
    }
    AppSnackBar.error(context, provider.errorMessage ?? 'No se pudo eliminar.');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PatientTasksProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('Tareas de ${widget.patientName}')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreate,
        tooltip: 'Crear tarea',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(child: _buildBody(provider)),
    );
  }

  Widget _buildBody(PatientTasksProvider provider) {
    if (provider.isLoading && provider.tasks.isEmpty) {
      return const LoadingState();
    }

    if (provider.errorMessage != null && provider.tasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(provider.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () =>
                    provider.load(widget.groupId, widget.patientId),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.tasks.isEmpty) {
      return const EmptyState(
        icon: Icons.assignment_outlined,
        message: 'Este paciente todavía no tiene tareas. Crea una con el botón +.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: provider.tasks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final task = provider.tasks[index];
        return TaskCard(
          task: task,
          trailing: IconButton(
            onPressed: () => _delete(task),
            icon: const Icon(Icons.delete_outline),
          ),
        );
      },
    );
  }
}
