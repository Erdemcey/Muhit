import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  // Ana sayfa başlığı
  static final TextStyle pageTitle = GoogleFonts.manrope(
    fontSize: 28,
    height: 1.25,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.9,
    color: AppColors.brand,
  );

  // Bölüm başlığı
  static final TextStyle sectionTitle = GoogleFonts.manrope(
    fontSize: 21,
    height: 1.35,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: AppColors.textPrimary,
  );

  // Kart başlığı
  static final TextStyle cardTitle = GoogleFonts.manrope(
    fontSize: 17,
    height: 1.4,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  // Normal metin
  static final TextStyle body = GoogleFonts.manrope(
    fontSize: 16,
    height: 1.55,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  // Alan etiketleri
  static final TextStyle label = GoogleFonts.manrope(
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Yardımcı açıklamalar
  static final TextStyle helper = GoogleFonts.manrope(
    fontSize: 14,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // Buton metinleri
  static final TextStyle button = GoogleFonts.manrope(
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.15,
  );

  // Analiz ve uygunluk puanları
  static final TextStyle score = GoogleFonts.manrope(
    fontSize: 28,
    height: 1.25,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: AppColors.primary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  // MUHİT marka yazısı
  static final TextStyle brandTitle = GoogleFonts.manrope(
    fontSize: 22,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: AppColors.cream,
  );

  // Koyu zemin üzerindeki açıklamalar
  static final TextStyle brandSubtitle = GoogleFonts.manrope(
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: AppColors.mint,
  );

  // Finansal değerler
  static final TextStyle financialValue = GoogleFonts.manrope(
    fontSize: 24,
    height: 1.3,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: AppColors.brand,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  // Küçük bilgi etiketleri
  static final TextStyle caption = GoogleFonts.manrope(
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );
}
