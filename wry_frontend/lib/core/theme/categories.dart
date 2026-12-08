import 'package:flutter/material.dart';
import 'package:wry_frontend/core/theme/app_colors.dart';

class RoutineCategory {
  final String label;
  final Color color;

  const RoutineCategory(this.label, this.color);
}

abstract final class Categories {
  static const cognitive = RoutineCategory(
    'Estimulación Cognitiva',
    AppColors.categoryCognitive,
  );
  static const mobility = RoutineCategory(
    'Movilidad Física / Fisioterapia',
    AppColors.categoryMobility,
  );
  static const hygiene = RoutineCategory(
    'Higiene y Aseo Personal',
    AppColors.categoryHygiene,
  );
  static const food = RoutineCategory(
    'Alimentación y Medicación',
    AppColors.categoryFood,
  );
  static const orientation = RoutineCategory(
    'Orientación y Memoria Afectiva',
    AppColors.categoryOrientation,
  );

  static const all = [cognitive, mobility, hygiene, food, orientation];
}
