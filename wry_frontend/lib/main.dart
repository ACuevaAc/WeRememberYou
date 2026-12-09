import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/theme/app_theme.dart';
import 'package:wry_frontend/features/family_groups/provider/active_patient_provider.dart';
import 'package:wry_frontend/features/family_groups/provider/family_groups_provider.dart';
import 'package:wry_frontend/features/patient_link/provider/patient_link_provider.dart';
import 'package:wry_frontend/features/tasks/provider/patient_day_provider.dart';
import 'package:wry_frontend/features/tasks/provider/patient_tasks_provider.dart';
import 'package:wry_frontend/features/tasks/provider/task_templates_provider.dart';
import 'package:wry_frontend/presentation/screens/welcome/welcome_screen.dart';
import 'package:wry_frontend/providers/auth_provider.dart';
import 'package:wry_frontend/providers/user_provider.dart';
import 'package:wry_frontend/routes.dart';
import 'package:wry_frontend/services/api_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(ApiClient.warmUp());
  runApp(const AppProviders());
}

class AppProviders extends StatelessWidget {
  const AppProviders({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => FamilyGroupsProvider()),
        ChangeNotifierProvider(create: (_) => ActivePatientProvider()),
        ChangeNotifierProvider(create: (_) => PatientLinkProvider()),
        ChangeNotifierProvider(create: (_) => TaskTemplatesProvider()),
        ChangeNotifierProvider(create: (_) => PatientTasksProvider()),
        ChangeNotifierProvider(create: (_) => PatientDayProvider()),
      ],
      child: const MainApp(),
    );
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WeRememberYou',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!auth.isInitialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!auth.isAuthenticated) {
          return const WelcomeScreen();
        }

        return homeForRole(auth.role);
      },
    );
  }
}
