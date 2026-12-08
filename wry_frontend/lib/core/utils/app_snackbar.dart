import 'package:flutter/material.dart';
import 'package:wry_frontend/core/theme/app_colors.dart';

abstract final class AppSnackBar {
  static void show(BuildContext context, String message, {Color? color}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  static void success(BuildContext context, String message) {
    show(context, message, color: AppColors.success);
  }

  static void error(BuildContext context, String message) {
    show(context, message, color: AppColors.danger);
  }
}
