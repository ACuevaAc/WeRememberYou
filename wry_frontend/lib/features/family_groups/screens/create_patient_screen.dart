import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:wry_frontend/core/theme/app_colors.dart';
import 'package:wry_frontend/core/utils/app_snackbar.dart';
import 'package:wry_frontend/core/utils/form_validators.dart';
import 'package:wry_frontend/features/family_groups/models/create_patient_result.dart';
import 'package:wry_frontend/features/family_groups/provider/family_groups_provider.dart';
import 'package:wry_frontend/presentation/widgets/app_text_field.dart';
import 'package:wry_frontend/presentation/widgets/primary_button.dart';

class CreatePatientScreen extends StatefulWidget {
  const CreatePatientScreen({super.key});

  @override
  State<CreatePatientScreen> createState() => _CreatePatientScreenState();
}

class _CreatePatientScreenState extends State<CreatePatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isSubmitting = false;
  CreatePatientResult? _result;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final provider = context.read<FamilyGroupsProvider>();
    final result = await provider.createPatient(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      medicalNotes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (result == null) {
      AppSnackBar.error(
        context,
        provider.errorMessage ?? 'No se pudo crear el paciente.',
      );
      return;
    }

    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo paciente')),
      body: SafeArea(
        child: _result == null ? _buildForm() : _buildResult(_result!),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(
            controller: _nameController,
            label: 'Nombre del paciente',
            icon: Icons.person_outline,
            validator: (value) => FormValidators.required(
              value,
              message: 'Escribe el nombre del paciente',
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phoneController,
            label: 'Teléfono (opcional)',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: FormValidators.phone,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _notesController,
            label: 'Notas médicas (opcional)',
            icon: Icons.note_outlined,
            maxLines: 4,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Crear paciente',
            isLoading: _isSubmitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  Widget _buildResult(CreatePatientResult result) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Paciente creado',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Comparte este PIN o QR con los familiares que quieran cuidar de '
          '${result.patientName}. También sirve para vincular su dispositivo.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                QrImageView(data: result.inviteCode, size: 200),
                const SizedBox(height: 12),
                Text(
                  result.inviteCode,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 6,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Hecho',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
