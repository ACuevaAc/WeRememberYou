import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/utils/app_navigation.dart';
import 'package:wry_frontend/core/utils/app_snackbar.dart';
import 'package:wry_frontend/core/utils/form_validators.dart';
import 'package:wry_frontend/features/patient_link/provider/patient_link_provider.dart';
import 'package:wry_frontend/presentation/widgets/app_text_field.dart';
import 'package:wry_frontend/presentation/widgets/primary_button.dart';
import 'package:wry_frontend/providers/auth_provider.dart';

class PatientLinkScreen extends StatefulWidget {
  const PatientLinkScreen({super.key});

  @override
  State<PatientLinkScreen> createState() => _PatientLinkScreenState();
}

class _PatientLinkScreenState extends State<PatientLinkScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    final linkProvider = context.read<PatientLinkProvider>();
    final auth = context.read<AuthProvider>();

    final data = await linkProvider.link(
      _codeController.text.trim().toUpperCase(),
    );

    if (!mounted) return;

    if (data == null) {
      AppSnackBar.error(
        context,
        linkProvider.errorMessage ?? 'No se pudo vincular el dispositivo.',
      );
      return;
    }

    await auth.establishSession(data);

    if (!mounted) return;

    openRoleHome(context, auth.role);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<PatientLinkProvider>().isLoading;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Vincular dispositivo')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.qr_code_2, size: 96),
                    const SizedBox(height: 16),
                    Text(
                      'Escribe el PIN que aparece en el QR para usar este '
                      'dispositivo como pantalla del paciente.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _codeController,
                      label: 'PIN del paciente',
                      icon: Icons.vpn_key_outlined,
                      validator: (value) => FormValidators.required(
                        value,
                        message: 'Escribe el PIN',
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Vincular dispositivo',
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
