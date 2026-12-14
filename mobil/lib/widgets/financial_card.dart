import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class FinancialCard extends StatelessWidget {
  final Map<String, dynamic> scenario;
  final Map<String, dynamic>? economics;

  const FinancialCard({super.key, required this.scenario, this.economics});

  num? _number(dynamic value) {
    final number = num.tryParse(value?.toString() ?? '');

    if (number == null || !number.isFinite) {
      return null;
    }

    return number;
  }

  String _formatMoney(dynamic value) {
    final number = _number(value);

    if (number == null) return 'Veri yok';

    final formatted = NumberFormat('#,##0.##', 'tr_TR').format(number);

    return '$formatted TL';
  }

  String _formatNumber(dynamic value) {
    final number = _number(value);

    if (number == null) return '—';

    return NumberFormat('#,##0.##', 'tr_TR').format(number);
  }

  @override
  Widget build(BuildContext context) {
    final breakEven = _number(scenario['breakEvenDaily']);

    final contributions = scenario['monthlyContribution'];

    final values = contributions is List ? contributions : <dynamic>[];

    final low = values.isNotEmpty ? _number(values[0]) : null;

    final normal = values.length > 1 ? _number(values[1]) : null;

    final high = values.length > 2 ? _number(values[2]) : null;

    final dailyOrders = _number(economics?['dailyOrders']);

    final basis = scenario['basis']?.toString();

    final magnitudes = [
      low,
      normal,
      high,
    ].whereType<num>().map((value) => value.abs()).toList();

    final maxValue = magnitudes.fold<double>(0, (previous, value) {
      return value > previous ? value.toDouble() : previous;
    });

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12, bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BAŞLIK
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  LucideIcons.calculator,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Finansal simülasyon', style: AppTextStyles.cardTitle),

                    const SizedBox(height: 3),

                    Text(
                      'Gider ve satış senaryoları',
                      style: AppTextStyles.helper,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // BAŞA BAŞ NOKTASI
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.brand,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      LucideIcons.target,
                      size: 22,
                      color: Colors.white,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'Başa baş noktası',
                        style: AppTextStyles.label.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  breakEven == null
                      ? 'Hesaplanamadı'
                      : '${_formatNumber(breakEven)} satış',
                  style: AppTextStyles.score.copyWith(
                    color: Colors.white,
                    fontSize: 32,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Aylık sabit giderleri karşılamak için '
                  'gereken günlük satış adedi.',
                  style: AppTextStyles.helper.copyWith(
                    color: const Color(0xFFD0E5DF),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // KULLANICI GİRDİLERİ
          if (economics != null) ...[
            Text('Hesaplama değerleri', style: AppTextStyles.cardTitle),

            const SizedBox(height: 12),

            _buildInfoRow(
              'Aylık sabit gider',
              _formatMoney(economics?['fixedCosts']),
            ),

            _buildInfoRow(
              'Ürün başına katkı',
              _formatMoney(economics?['unitMargin']),
            ),

            _buildInfoRow(
              'Günlük satış',
              _formatNumber(economics?['dailyOrders']),
            ),

            _buildInfoRow(
              'Aylık çalışma günü',
              _formatNumber(economics?['days']),
            ),

            const SizedBox(height: 20),
          ],

          // SATIŞ SENARYOLARI
          Text('Aylık satış senaryoları', style: AppTextStyles.cardTitle),

          const SizedBox(height: 6),

          Text(
            'Satış adedi değişirse sabit giderlerden '
            'sonra kalan tutar nasıl değişir?',
            style: AppTextStyles.helper,
          ),

          const SizedBox(height: 16),

          _buildScenario(
            title: '%20 düşük satış',
            value: low,
            dailySales: dailyOrders == null ? null : dailyOrders * 0.8,
            maxValue: maxValue,
          ),

          const SizedBox(height: 14),

          _buildScenario(
            title: 'Temel senaryo',
            value: normal,
            dailySales: dailyOrders,
            maxValue: maxValue,
          ),

          const SizedBox(height: 14),

          _buildScenario(
            title: '%20 yüksek satış',
            value: high,
            dailySales: dailyOrders == null ? null : dailyOrders * 1.2,
            maxValue: maxValue,
          ),

          const SizedBox(height: 20),

          // FİNANSAL DURUM AÇIKLAMASI
          if (normal != null) _buildResultNotice(normal),

          const SizedBox(height: 16),

          // HESAPLAMA YÖNTEMİ
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              tilePadding: const EdgeInsets.symmetric(horizontal: 12),
              childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
              leading: const Icon(
                LucideIcons.info,
                color: AppColors.primary,
                size: 20,
              ),
              title: Text('Nasıl hesaplandı?', style: AppTextStyles.label),
              children: [
                Text(
                  'Günlük başa baş satış adedi = '
                  'Aylık sabit gider ÷ '
                  '(Ürün başına katkı × Çalışma günü)',
                  style: AppTextStyles.body,
                ),

                const SizedBox(height: 12),

                Text(
                  'Ürün başına katkı, satış fiyatından '
                  'ürüne ait değişken maliyetlerin '
                  'çıkarılmasıyla elde edilir.',
                  style: AppTextStyles.helper,
                ),

                if (basis != null && basis.isNotEmpty) ...[
                  const SizedBox(height: 12),

                  Text(basis, style: AppTextStyles.helper),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // BİLGİLENDİRME
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warningSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  LucideIcons.triangleAlert,
                  color: AppColors.warning,
                  size: 18,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'Sonuçlar girdiğiniz gider ve satış '
                    'varsayımlarına dayanır. Gerçek satış '
                    'tahmini veya net kâr garantisi sunmaz.',
                    style: AppTextStyles.helper.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SENARYO KARTI

  Widget _buildScenario({
    required String title,
    required num? value,
    required num? dailySales,
    required double maxValue,
  }) {
    final Color color;
    final Color background;
    final IconData icon;

    if (value == null) {
      color = AppColors.textSecondary;
      background = AppColors.background;
      icon = LucideIcons.info;
    } else if (value > 0) {
      color = AppColors.success;
      background = AppColors.successSubtle;
      icon = LucideIcons.trendingUp;
    } else if (value < 0) {
      color = AppColors.error;
      background = AppColors.errorSubtle;
      icon = LucideIcons.trendingDown;
    } else {
      color = AppColors.warning;
      background = AppColors.warningSubtle;
      icon = LucideIcons.minus;
    }

    final progress = value == null || maxValue == 0
        ? 0.0
        : (value.abs() / maxValue).clamp(0.0, 1.0).toDouble();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.label.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            value != null && value > 0
                ? '+${_formatMoney(value)}'
                : _formatMoney(value),
            style: AppTextStyles.sectionTitle.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),

          if (dailySales != null) ...[
            const SizedBox(height: 4),

            Text(
              'Günlük ${_formatNumber(dailySales)} satış',
              style: AppTextStyles.helper,
            ),
          ],

          if (value != null) ...[
            const SizedBox(height: 12),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                color: color,
                backgroundColor: color.withValues(alpha: 0.12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // SONUÇ AÇIKLAMASI

  Widget _buildResultNotice(num value) {
    final String message;
    final Color color;
    final Color background;

    if (value > 0) {
      message =
          'Temel senaryoda sabit giderler karşılandıktan '
          'sonra aylık ${_formatMoney(value)} kalıyor.';

      color = AppColors.success;
      background = AppColors.successSubtle;
    } else if (value < 0) {
      message =
          'Temel senaryoda aylık '
          '${_formatMoney(value.abs())} açık oluşuyor.';

      color = AppColors.error;
      background = AppColors.errorSubtle;
    } else {
      message =
          'Temel senaryoda başa baş noktasındasınız. '
          'Sabit giderler tam olarak karşılanıyor.';

      color = AppColors.warning;
      background = AppColors.warningSubtle;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.info, color: color, size: 20),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              message,
              style: AppTextStyles.helper.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BİLGİ SATIRI

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.helper)),

          const SizedBox(width: 12),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTextStyles.label.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
