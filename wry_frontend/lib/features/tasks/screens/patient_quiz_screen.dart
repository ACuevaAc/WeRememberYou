import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/theme/app_colors.dart';
import 'package:wry_frontend/core/utils/app_snackbar.dart';
import 'package:wry_frontend/features/tasks/models/patient_task.dart';
import 'package:wry_frontend/features/tasks/provider/patient_day_provider.dart';

class PatientQuizScreen extends StatefulWidget {
  final PatientTask task;

  const PatientQuizScreen({super.key, required this.task});

  @override
  State<PatientQuizScreen> createState() => _PatientQuizScreenState();
}

class _PatientQuizScreenState extends State<PatientQuizScreen> {
  int? _answeredId;
  bool? _isCorrect;
  bool _saving = false;

  Future<void> _answer(int optionId, bool isCorrect) async {
    if (_answeredId != null || _saving) return;

    setState(() {
      _answeredId = optionId;
      _isCorrect = isCorrect;
      _saving = true;
    });

    final provider = context.read<PatientDayProvider>();
    final ok = await provider.execute(
      widget.task,
      'done',
      answeredOptionId: optionId,
    );

    if (!mounted) return;
    setState(() => _saving = false);

    if (!ok) {
      AppSnackBar.error(context, provider.errorMessage ?? 'No se pudo guardar.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _image();

    return Scaffold(
      appBar: AppBar(title: const Text('Pregunta')),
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
              widget.task.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            for (final option in widget.task.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  height: 64,
                  child: _OptionButton(
                    label: option.label,
                    state: _stateFor(option.id, option.isCorrect),
                    onPressed: _answeredId == null
                        ? () => _answer(option.id, option.isCorrect)
                        : null,
                  ),
                ),
              ),
            if (_isCorrect != null) ...[
              const SizedBox(height: 12),
              Text(
                _isCorrect! ? '¡Muy bien!' : 'Casi, pero lo has hecho genial',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _isCorrect! ? AppColors.success : AppColors.warning,
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 56,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Volver', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _OptionState _stateFor(int id, bool isCorrect) {
    if (_answeredId == null) return _OptionState.idle;
    if (isCorrect) return _OptionState.correct;
    if (id == _answeredId) return _OptionState.wrong;
    return _OptionState.idle;
  }

  Uint8List? _image() {
    final data = widget.task.imageBase64;
    if (data == null || data.isEmpty) return null;
    try {
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }
}

enum _OptionState { idle, correct, wrong }

class _OptionButton extends StatelessWidget {
  final String label;
  final _OptionState state;
  final VoidCallback? onPressed;

  const _OptionButton({
    required this.label,
    required this.state,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptionState.correct => AppColors.success,
      _OptionState.wrong => AppColors.danger,
      _OptionState.idle => AppColors.primary,
    };

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: state == _OptionState.idle
            ? AppColors.surface
            : color,
        foregroundColor: state == _OptionState.idle
            ? AppColors.textPrimary
            : Colors.white,
        side: BorderSide(color: color, width: 2),
      ),
      child: Text(label, style: const TextStyle(fontSize: 22)),
    );
  }
}
