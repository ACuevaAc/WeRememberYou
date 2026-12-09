import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/theme/app_colors.dart';
import 'package:wry_frontend/features/tasks/models/patient_task.dart';
import 'package:wry_frontend/features/tasks/provider/patient_day_provider.dart';
import 'package:wry_frontend/features/tasks/screens/patient_quiz_screen.dart';
import 'package:wry_frontend/features/tasks/screens/patient_task_detail_screen.dart';
import 'package:wry_frontend/presentation/widgets/empty_state.dart';
import 'package:wry_frontend/presentation/widgets/loading_state.dart';
import 'package:wry_frontend/presentation/widgets/task_card.dart';

class PatientTasksView extends StatefulWidget {
  const PatientTasksView({super.key});

  @override
  State<PatientTasksView> createState() => _PatientTasksViewState();
}

class _PatientTasksViewState extends State<PatientTasksView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PatientDayProvider>().load();
    });
  }

  void _open(PatientTask task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => task.isQuiz
            ? PatientQuizScreen(task: task)
            : PatientTaskDetailScreen(task: task),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PatientDayProvider>();

    return RefreshIndicator(
      onRefresh: provider.load,
      child: _buildBody(provider),
    );
  }

  Widget _buildBody(PatientDayProvider provider) {
    if (provider.isLoading && provider.tasks.isEmpty) {
      return const LoadingState();
    }

    if (provider.errorMessage != null && provider.tasks.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          Center(
            child: Column(
              children: [
                Text(provider.errorMessage!),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: provider.load,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (provider.tasks.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 120),
          EmptyState(
            icon: Icons.assignment_outlined,
            message: 'Todavía no tienes tareas.',
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: provider.tasks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final task = provider.tasks[index];
        return TaskCard(
          task: task,
          onTap: () => _open(task),
          trailing: _statusIcon(task),
        );
      },
    );
  }

  Widget? _statusIcon(PatientTask task) {
    if (task.isDone) {
      return const Icon(Icons.check_circle, color: AppColors.success, size: 28);
    }
    if (task.isSkipped) {
      return const Icon(Icons.remove_circle, color: AppColors.warning, size: 28);
    }
    return const Icon(Icons.chevron_right);
  }
}
