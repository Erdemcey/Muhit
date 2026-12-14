import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      // Genel arka plan
      scaffoldBackgroundColor: AppColors.background,

      // MUHİT renk sistemi
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primarySubtle,
        onPrimaryContainer: AppColors.brand,

        secondary: AppColors.mint,
        onSecondary: AppColors.onMint,
        secondaryContainer: AppColors.primarySubtle,
        onSecondaryContainer: AppColors.brand,

        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        surfaceTint: Colors.transparent,

        error: AppColors.error,
        onError: AppColors.onError,
        errorContainer: AppColors.errorSubtle,

        outline: AppColors.inputBorder,
        outlineVariant: AppColors.border,

        shadow: Color(0x14051625),
        scrim: AppColors.overlay,
      ),

      // Genel yazı tipi
      textTheme: GoogleFonts.manropeTextTheme().apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),

      // Dokunma efektleri
      splashFactory: InkRipple.splashFactory,
      splashColor: const Color(0x3086F2D6),
      highlightColor: const Color(0x1586F2D6),

      // Üst başlık çubuğu
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.brand,
        foregroundColor: AppColors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTextStyles.brandTitle,

        iconTheme: const IconThemeData(color: AppColors.mint, size: 24),

        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: AppColors.brand,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),

      // Ana butonlar
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              disabledBackgroundColor: AppColors.disabledBackground,
              disabledForegroundColor: AppColors.disabledText,
              elevation: 0,
              shadowColor: Colors.transparent,
              minimumSize: const Size(0, 50),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              textStyle: AppTextStyles.button,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ).copyWith(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.disabled)) {
                  return AppColors.disabledBackground;
                }

                if (states.contains(WidgetState.pressed)) {
                  return AppColors.primaryPressed;
                }

                return AppColors.primary;
              }),
            ),
      ),

      // Dolgulu butonlar
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brand,
          foregroundColor: AppColors.cream,
          disabledBackgroundColor: AppColors.disabledBackground,
          disabledForegroundColor: AppColors.disabledText,
          minimumSize: const Size(0, 50),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: AppTextStyles.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      // Çerçeveli butonlar
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.brand,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: const BorderSide(color: AppColors.inputBorder, width: 1),
          textStyle: AppTextStyles.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      // Metin butonları
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brand,
          minimumSize: const Size(48, 48),
          textStyle: AppTextStyles.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      // Metin seçimi ve imleç
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.brand,
        selectionColor: Color(0x6686F2D6),
        selectionHandleColor: AppColors.brand,
      ),

      // Metin giriş alanları
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,

        hintStyle: AppTextStyles.body.copyWith(
          color: AppColors.placeholder,
          fontSize: 15,
        ),

        labelStyle: AppTextStyles.label.copyWith(
          color: AppColors.textSecondary,
        ),

        floatingLabelStyle: AppTextStyles.label.copyWith(
          color: AppColors.brand,
          fontWeight: FontWeight.w700,
        ),

        prefixIconColor: AppColors.brand,
        suffixIconColor: AppColors.textSecondary,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 15,
        ),

        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.inputBorder, width: 1),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.brand, width: 1.8),
        ),

        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.8),
        ),
      ),

      // Analiz ve bilgi kartları
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0x10051625),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),

      // Alttan açılan paneller
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.surface,
        modalBarrierColor: AppColors.overlay,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),

      // Alt gezinme çubuğu
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.brand,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: AppTextStyles.label.copyWith(
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: AppTextStyles.label,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showUnselectedLabels: true,
        showSelectedLabels: true,
      ),

      // Seçim etiketleri
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.mint,
        disabledColor: AppColors.disabledBackground,
        checkmarkColor: AppColors.brand,
        labelStyle: AppTextStyles.label.copyWith(color: AppColors.brand),
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),

      // Bildirim mesajları
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.brand,
        actionTextColor: AppColors.mint,
        contentTextStyle: AppTextStyles.body.copyWith(
          color: AppColors.cream,
          fontSize: 14,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      // Ayırıcı çizgiler
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),

      // İkonlar
      iconTheme: const IconThemeData(color: AppColors.textSecondary, size: 24),

      // Yükleme göstergeleri
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.brand,
        linearTrackColor: AppColors.primarySubtle,
        circularTrackColor: AppColors.primarySubtle,
      ),

      // Liste elemanları
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.brand,
        textColor: AppColors.textPrimary,
        titleTextStyle: AppTextStyles.label,
        subtitleTextStyle: AppTextStyles.helper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      // Açılır bilgi kartları
      expansionTileTheme: const ExpansionTileThemeData(
        backgroundColor: AppColors.surface,
        collapsedBackgroundColor: AppColors.surface,
        iconColor: AppColors.brand,
        collapsedIconColor: AppColors.textSecondary,
        textColor: AppColors.brand,
        collapsedTextColor: AppColors.textPrimary,
      ),
    );
  }
}
