import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/utils/app_snackbar.dart';
import 'package:wry_frontend/core/utils/form_validators.dart';
import 'package:wry_frontend/features/family_groups/provider/family_groups_provider.dart';
import 'package:wry_frontend/presentation/widgets/app_text_field.dart';
import 'package:wry_frontend/presentation/widgets/primary_button.dart';

class JoinGroupScreen extends StatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  State<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends State<JoinGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final provider = context.read<FamilyGroupsProvider>();
    final ok = await provider.joinGroup(
      _codeController.text.trim().toUpperCase(),
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (!ok) {
      AppSnackBar.error(
        context,
        provider.errorMessage ?? 'No se pudo unir al grupo.',
      );
      return;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unirse a un grupo')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Introduce el PIN que te ha compartido el cuidador principal.',
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _codeController,
                label: 'PIN del grupo',
                icon: Icons.vpn_key_outlined,
                validator: (value) => FormValidators.required(
                  value,
                  message: 'Escribe el PIN del grupo',
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Unirme',
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
