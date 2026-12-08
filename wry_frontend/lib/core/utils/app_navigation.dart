import 'package:flutter/material.dart';
import 'package:wry_frontend/routes.dart';

void openRoleHome(BuildContext context, String? role) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => homeForRole(role)),
    (route) => false,
  );
}

void openAuthScreen(BuildContext context, Widget screen) {
  Navigator.of(context)
      .pushReplacement(MaterialPageRoute<void>(builder: (_) => screen));
}
