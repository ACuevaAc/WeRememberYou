import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/main.dart';
import 'package:wry_frontend/providers/auth_provider.dart';

Widget _wrap() {
  return ChangeNotifierProvider(
    create: (_) => AuthProvider(),
    child: const MaterialApp(home: AuthGate()),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sin sesión muestra la bienvenida', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});

    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('WeRememberYou'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });

  testWidgets('con sesión entra al shell del rol', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'token': 'token-prueba',
      'user_data': jsonEncode({
        'id': 1,
        'name': 'Cuidador',
        'email': 'cuidador@example.com',
        'role': 'u',
        'is_active': true,
      }),
    });

    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('Pacientes'), findsWidgets);
    expect(find.text('Inicio'), findsWidgets);
  });
}
