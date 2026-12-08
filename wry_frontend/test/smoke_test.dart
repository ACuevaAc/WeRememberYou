import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/theme/app_theme.dart';
import 'package:wry_frontend/presentation/screens/admin/manage_users_screen.dart';
import 'package:wry_frontend/presentation/screens/dashboard/admin_dashboard_screen.dart';
import 'package:wry_frontend/presentation/screens/dashboard/caregiver_dashboard_screen.dart';
import 'package:wry_frontend/presentation/screens/dashboard/patient_dashboard_screen.dart';
import 'package:wry_frontend/presentation/screens/login/login_screen.dart';
import 'package:wry_frontend/presentation/screens/register/register_screen.dart';
import 'package:wry_frontend/presentation/screens/welcome/welcome_screen.dart';
import 'package:wry_frontend/providers/auth_provider.dart';
import 'package:wry_frontend/providers/user_provider.dart';

Widget _app(Widget child, {double textScale = 1}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => UserProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, appChild) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: appChild!,
        );
      },
      home: child,
    ),
  );
}

Future<void> _pumpAt(
  WidgetTester tester,
  Widget child,
  Size size, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_app(child, textScale: textScale));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('la pantalla de bienvenida muestra las acciones', (tester) async {
    await _pumpAt(tester, const WelcomeScreen(), const Size(360, 640));

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Crear cuenta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el inicio de sesión funciona en móvil', (tester) async {
    await _pumpAt(tester, const LoginScreen(), const Size(320, 568));

    expect(find.text('Accede a tu cuenta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el registro funciona en móvil', (tester) async {
    await _pumpAt(tester, const RegisterScreen(), const Size(360, 640));

    expect(find.text('Crea tu cuenta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el panel del cuidador no desborda', (tester) async {
    await _pumpAt(
      tester,
      const CaregiverDashboardScreen(),
      const Size(390, 760),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el panel del paciente no desborda', (tester) async {
    await _pumpAt(tester, const PatientDashboardScreen(), const Size(390, 760));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el panel del administrador no desborda', (tester) async {
    await _pumpAt(tester, const AdminDashboardScreen(), const Size(390, 760));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el inicio de sesión mantiene el formulario en escritorio', (
    tester,
  ) async {
    await _pumpAt(tester, const LoginScreen(), const Size(1280, 800));

    expect(find.text('Accede a tu cuenta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el registro mantiene el formulario en escritorio', (
    tester,
  ) async {
    await _pumpAt(tester, const RegisterScreen(), const Size(1280, 800));

    expect(find.text('Crea tu cuenta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la gestión de usuarios no desborda en móvil', (tester) async {
    await _pumpAt(
      tester,
      const Scaffold(body: ManageUsersScreen()),
      const Size(390, 760),
    );

    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la gestión de usuarios no desborda en escritorio', (
    tester,
  ) async {
    await _pumpAt(
      tester,
      const Scaffold(body: ManageUsersScreen()),
      const Size(1280, 800),
    );

    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el inicio de sesión soporta texto ampliado', (tester) async {
    await _pumpAt(
      tester,
      const LoginScreen(),
      const Size(320, 568),
      textScale: 1.3,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('el panel soporta texto ampliado', (tester) async {
    await _pumpAt(
      tester,
      const CaregiverDashboardScreen(),
      const Size(390, 760),
      textScale: 1.3,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('el panel usa navegación lateral en escritorio', (tester) async {
    await _pumpAt(
      tester,
      const CaregiverDashboardScreen(),
      const Size(1280, 800),
    );

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el panel del administrador usa navegación lateral', (
    tester,
  ) async {
    await _pumpAt(tester, const AdminDashboardScreen(), const Size(1280, 800));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
