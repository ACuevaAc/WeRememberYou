import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:wry_frontend/core/theme/categories.dart';
import 'package:wry_frontend/features/tasks/models/patient_task.dart';

class TaskCard extends StatelessWidget {
  final PatientTask task;
  final VoidCallback? onTap;
  final Widget? trailing;

  const TaskCard({super.key, required this.task, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    final category = Categories.byKey(task.category);
    final theme = Theme.of(context);
    final image = _image();

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: category.color, width: 3),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (image != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    image,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.label, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 2),
                    Text(task.title, style: theme.textTheme.titleMedium),
                    if (task.instructions != null &&
                        task.instructions!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.instructions!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                    if (task.durationMinutes != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${task.durationMinutes} min',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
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
