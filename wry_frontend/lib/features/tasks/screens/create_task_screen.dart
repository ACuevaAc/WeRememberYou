import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/theme/app_colors.dart';
import 'package:wry_frontend/core/theme/categories.dart';
import 'package:wry_frontend/core/utils/app_snackbar.dart';
import 'package:wry_frontend/core/utils/form_validators.dart';
import 'package:wry_frontend/features/tasks/data/task_templates.dart';
import 'package:wry_frontend/features/tasks/models/task_template.dart';
import 'package:wry_frontend/features/tasks/provider/patient_tasks_provider.dart';
import 'package:wry_frontend/presentation/widgets/app_text_field.dart';
import 'package:wry_frontend/presentation/widgets/primary_button.dart';

class CreateTaskScreen extends StatefulWidget {
  final int groupId;
  final int patientId;
  final String patientName;

  const CreateTaskScreen({
    super.key,
    required this.groupId,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _questionController = TextEditingController();
  final _instructionsController = TextEditingController();
  final List<TextEditingController> _options = [
    TextEditingController(),
    TextEditingController(),
  ];

  String _category = Categories.orientation.key;
  int _correctIndex = 0;
  Uint8List? _image;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _questionController.dispose();
    _instructionsController.dispose();
    for (final controller in _options) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _addTemplate(TaskTemplate template) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final provider = context.read<PatientTasksProvider>();
    final ok = await provider.createFromTemplate(template);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!ok) {
      AppSnackBar.error(context, provider.errorMessage ?? 'No se pudo crear.');
      return;
    }

    AppSnackBar.success(context, 'Tarea asignada a ${widget.patientName}.');
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 60,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() => _image = bytes);
  }

  void _addOption() {
    if (_options.length >= 4) return;
    setState(() => _options.add(TextEditingController()));
  }

  void _removeOption(int index) {
    if (_options.length <= 2) return;
    setState(() {
      _options.removeAt(index).dispose();
      if (_correctIndex >= _options.length) _correctIndex = _options.length - 1;
    });
  }

  Future<void> _submitQuiz() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final labels = _options.map((item) => item.text.trim()).toList();

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final provider = context.read<PatientTasksProvider>();
    final title = _titleController.text.trim();
    final ok = await provider.createQuiz(
      title: title,
      category: _category,
      options: labels,
      correctIndex: _correctIndex,
      instructions: _instructionsController.text.trim().isEmpty
          ? null
          : _instructionsController.text.trim(),
      imageBase64: _image == null ? null : base64Encode(_image!),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!ok) {
      AppSnackBar.error(context, provider.errorMessage ?? 'No se pudo crear.');
      return;
    }

    AppSnackBar.success(context, 'Tarea asignada a ${widget.patientName}.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Tarea para ${widget.patientName}'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Plantillas'),
              Tab(text: 'Personalizada'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [_buildTemplates(), _buildQuizForm()],
          ),
        ),
      ),
    );
  }

  Widget _buildTemplates() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final category in Categories.all)
          if (TaskTemplates.byCategory(category.key).isNotEmpty) ...[
            Text(
              category.label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: category.color,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final template in TaskTemplates.byCategory(category.key))
                  _TemplateChip(
                    template: template,
                    color: category.color,
                    onTap: _isSubmitting
                        ? null
                        : () => _addTemplate(template),
                  ),
              ],
            ),
            const SizedBox(height: 20),
          ],
      ],
    );
  }

  Widget _buildQuizForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(
            controller: _titleController,
            label: 'Título',
            validator: (value) => FormValidators.required(
              value,
              message: 'Escribe un título',
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Categoría'),
            items: [
              for (final category in Categories.all)
                DropdownMenuItem(
                  value: category.key,
                  child: Text(category.label),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _category = value);
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _questionController,
            decoration: const InputDecoration(
              labelText: 'Pregunta',
              helperText: 'Ejemplo: ¿Quién es tu hija?',
            ),
            validator: FormValidators.required,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _instructionsController,
            label: 'Pista o instrucciones (opcional)',
            maxLines: 2,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(_image == null ? 'Añadir foto' : 'Cambiar foto'),
                ),
              ),
              if (_image != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => setState(() => _image = null),
                  icon: const Icon(Icons.close),
                ),
              ],
            ],
          ),
          if (_image != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                _image!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text('Respuestas', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var i = 0; i < _options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() => _correctIndex = i),
                    icon: Icon(
                      _correctIndex == i
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                    ),
                  ),
                  Expanded(
                    child: AppTextField(
                      controller: _options[i],
                      label: 'Respuesta ${i + 1}',
                      validator: FormValidators.required,
                    ),
                  ),
                  IconButton(
                    onPressed: _options.length > 2 ? () => _removeOption(i) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                ],
              ),
            ),
          if (_options.length < 4)
            TextButton.icon(
              onPressed: _addOption,
              icon: const Icon(Icons.add),
              label: const Text('Añadir respuesta'),
            ),
          const SizedBox(height: 8),
          Text(
            'Marca con el círculo la respuesta correcta.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Crear tarea',
            isLoading: _isSubmitting,
            onPressed: _submitQuiz,
          ),
        ],
      ),
    );
  }
}

class _TemplateChip extends StatelessWidget {
  final TaskTemplate template;
  final Color color;
  final VoidCallback? onTap;

  const _TemplateChip({
    required this.template,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      avatar: Icon(Icons.add, size: 18, color: color),
      label: Text(template.title),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: color),
      ),
      backgroundColor: AppColors.surface,
    );
  }
}
