import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/utils/app_snackbar.dart';
import 'package:wry_frontend/features/tasks/models/patient_task.dart';
import 'package:wry_frontend/features/tasks/provider/patient_day_provider.dart';

class PatientTaskDetailScreen extends StatelessWidget {
  final PatientTask task;

  const PatientTaskDetailScreen({super.key, required this.task});

  Future<void> _mark(BuildContext context, String status) async {
    final provider = context.read<PatientDayProvider>();
    final ok = await provider.execute(task, status);
    if (!context.mounted) return;
    if (ok) {
      Navigator.pop(context);
      return;
    }
    AppSnackBar.error(context, provider.errorMessage ?? 'No se pudo guardar.');
  }

  @override
  Widget build(BuildContext context) {
    final image = _image();

    return Scaffold(
      appBar: AppBar(title: const Text('Tarea')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (image != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  image,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),
            ],
            Text(
              task.title,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            if (task.instructions != null) ...[
              const SizedBox(height: 12),
              Text(task.instructions!, style: const TextStyle(fontSize: 20)),
            ],
            if (task.durationMinutes != null) ...[
              const SizedBox(height: 8),
              Text('${task.durationMinutes} minutos'),
            ],
            const SizedBox(height: 32),
            SizedBox(
              height: 64,
              child: FilledButton.icon(
                onPressed: () => _mark(context, 'done'),
                icon: const Icon(Icons.check, size: 28),
                label: const Text('Hecha', style: TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 56,
              child: OutlinedButton.icon(
                onPressed: () => _mark(context, 'skipped'),
                icon: const Icon(Icons.close),
                label: const Text('Omitir', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Uint8List? _image() {
    final data = task.imageBase64;
    if (data == null || data.isEmpty) return null;
    try {
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }
}
