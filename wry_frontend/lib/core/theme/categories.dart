import 'package:flutter/material.dart';
import 'package:wry_frontend/core/theme/app_colors.dart';

class RoutineCategory {
  final String key;
  final String label;
  final Color color;

  const RoutineCategory(this.key, this.label, this.color);
}

abstract final class Categories {
  static const cognitive = RoutineCategory(
    'cognitive',
    'Estimulación Cognitiva',
    AppColors.categoryCognitive,
  );
  static const mobility = RoutineCategory(
    'mobility',
    'Movilidad Física / Fisioterapia',
    AppColors.categoryMobility,
  );
  static const hygiene = RoutineCategory(
    'hygiene',
    'Higiene y Aseo Personal',
    AppColors.categoryHygiene,
  );
  static const food = RoutineCategory(
    'food',
    'Alimentación y Medicación',
    AppColors.categoryFood,
  );
  static const orientation = RoutineCategory(
    'orientation',
    'Orientación y Memoria Afectiva',
    AppColors.categoryOrientation,
  );

  static const all = [cognitive, mobility, hygiene, food, orientation];

  static RoutineCategory byKey(String key) {
    return all.firstWhere(
      (category) => category.key == key,
      orElse: () => cognitive,
    );
  }
}
