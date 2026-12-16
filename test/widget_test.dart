import 'package:flutter_test/flutter_test.dart';
import 'package:wardi/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

void main() {
  test('AppColors constants check', () {
    expect(AppColors.background, const Color(0xFFF8F5F0));
    expect(AppColors.secondary, const Color(0xFFE8D9CE));
    expect(AppColors.primary, const Color(0xFFC99F91));
    expect(AppColors.brown, const Color(0xFF55443E));
    expect(AppColors.darkText, const Color(0xFF292725));
    expect(AppColors.white, const Color(0xFFFFFFFF));
    expect(AppColors.border, const Color(0xFFEAE3DC));
  });
}
