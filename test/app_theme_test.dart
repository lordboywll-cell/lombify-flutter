import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lombify_app/utils/app_theme.dart';
import 'package:lombify_app/utils/routes.dart';

void main() {
  test('tema memakai warna ungu PABW sebagai primary', () {
    final theme = AppTheme.build(useGoogleFonts: false);
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(AppColors.primary, const Color(0xFF7C3AED));
  });

  test('gradient background berisi 4 warna PABW', () {
    expect(AppColors.backgroundGradient.colors.length, 4);
    expect(AppColors.backgroundGradient.colors.first, const Color(0xFFF5F3FF));
    expect(AppColors.backgroundGradient.colors.last, const Color(0xFFBAE6FD));
  });

  test('nama route admin lomba', () {
    expect(Routes.adminLomba, '/admin/lomba');
  });
}
