import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:werq/theme/app_colors.dart';

void main() {
  test('AppColors gold primary is defined', () {
    expect(AppColors.goldPrimary, const Color(0xFFFFD54F));
  });
}
