import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  // Sayfa başlığı
  static final TextStyle pageTitle = GoogleFonts.inter(
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  // Bölüm başlığı
  static final TextStyle sectionTitle = GoogleFonts.inter(
    fontSize: 22,
    height: 30 / 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Kart başlığı
  static final TextStyle cardTitle = GoogleFonts.inter(
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Normal metin
  static final TextStyle body = GoogleFonts.inter(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  // Alan etiketleri
  static final TextStyle label = GoogleFonts.inter(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  // Yardımcı açıklamalar
  static final TextStyle helper = GoogleFonts.inter(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // Buton yazıları
  static final TextStyle button = GoogleFonts.inter(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
  );

  // Fırsat puanları
  static final TextStyle score = GoogleFonts.inter(
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
