import 'package:flutter/material.dart';

abstract final class AppColors {
  // MUHİT marka renkleri
  static const Color brand = Color(0xFF102E35);
  static const Color primary = Color(0xFF006754);
  static const Color primaryPressed = Color(0xFF004D40);
  static const Color primarySubtle = Color(0xFFE8F5F1);

  // Arka planlar
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);

  // Metin renkleri
  static const Color textPrimary = Color(0xFF102E35);
  static const Color textSecondary = Color(0xFF475569);

  // Kenarlıklar
  static const Color border = Color(0xFFE2E8F0);
  static const Color inputBorder = Color(0xFF64748B);

  // Durum renkleri
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFB45309);
  static const Color error = Color(0xFFB91C1C);
  static const Color info = Color(0xFF1D4ED8);

  // Durum arka planları
  static const Color successSubtle = Color(0xFFF0FDF4);
  static const Color warningSubtle = Color(0xFFFFF7ED);
  static const Color errorSubtle = Color(0xFFFEF2F2);
  static const Color infoSubtle = Color(0xFFEFF6FF);

  // Pasif bileşenler
  static const Color disabledBackground = Color(0xFFE2E8F0);
  static const Color disabledText = Color(0xFF475569);
  static const Color placeholder = Color(0xFF64748B);

  // Buton metinleri
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onError = Color(0xFFFFFFFF);

  // Panel arka planı
  static const Color overlay = Color(0x66102E35);

  // Harita işaretçileri
  static const Color recommendedPin = Color(0xFF006754);
  static const Color competitorPin = Color(0xFFF97316);
  static const Color propertyPin = Color(0xFF7C3AED);

  // 800 metrelik analiz alanı
  static const Color selectedArea = Color(0x1F006754);
  static const Color analysisCircle = Color(0xFF006754);

  // Sohbet ekranı
  static const Color userMessage = Color(0xFF006754);
  static const Color assistantMessage = Color(0xFFFFFFFF);
  static const Color chatBackground = Color(0xFFF8FAFC);

  // Analiz kartları
  static const Color opportunity = Color(0xFF006754);
  static const Color risk = Color(0xFFB45309);
  static const Color property = Color(0xFF7C3AED);

  // Yoğunluk haritası
  static const Color heatmapLow = Color(0xFFCCFBF1);
  static const Color heatmapMediumLow = Color(0xFF5EEAD4);
  static const Color heatmapMedium = Color(0xFF14B8A6);
  static const Color heatmapMediumHigh = Color(0xFF006754);
  static const Color heatmapHigh = Color(0xFF102E35);
}
