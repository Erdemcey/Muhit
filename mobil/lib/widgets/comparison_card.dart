import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class ComparisonCard extends StatelessWidget {
  final Map<String, dynamic> firstAnalysis;
  final Map<String, dynamic> secondAnalysis;

  const ComparisonCard({
    super.key,
    required this.firstAnalysis,
    required this.secondAnalysis,
  });

  Map<String, dynamic> _getIntent(Map<String, dynamic> analysis) {
    final intent = analysis['intent'];

    if (intent is Map<String, dynamic>) {
      return intent;
    }

    return {};
  }

  Map<String, dynamic>? _getLocation(Map<String, dynamic> analysis) {
    final locations = analysis['locations'];

    if (locations is List && locations.isNotEmpty) {
      final first = locations.first;

      if (first is Map<String, dynamic>) {
        return first;
      }
    }

    return null;
  }

  String _formatNumber(dynamic value) {
    final number = num.tryParse(value?.toString() ?? '');

    if (number == null || !number.isFinite) {
      return '—';
    }

    return NumberFormat('#,##0.#', 'tr_TR').format(number);
  }

  int? _propertyCount(
    Map<String, dynamic> analysis,
    Map<String, dynamic> location,
  ) {
    final properties = analysis['properties'];
    final locationId = location['id']?.toString();

    if (properties is! List || locationId == null) {
      return null;
    }

    return properties.where((property) {
      return property is Map &&
          property['locationId']?.toString() == locationId;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final firstIntent = _getIntent(firstAnalysis);
    final secondIntent = _getIntent(secondAnalysis);

    final firstLocation = _getLocation(firstAnalysis);
    final secondLocation = _getLocation(secondAnalysis);

    if (firstLocation == null || secondLocation == null) {
      return const SizedBox.shrink();
    }

    final firstSector = firstIntent['sectorLabel']?.toString() ?? 'Sektör 1';

    final secondSector = secondIntent['sectorLabel']?.toString() ?? 'Sektör 2';

    final city = firstIntent['city']?.toString() ?? '';

    final partialCoverage =
        firstLocation['coverage'] == 'partial' ||
        secondLocation['coverage'] == 'partial';

    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  LucideIcons.chartColumn,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sektör karşılaştırması',
                      style: AppTextStyles.cardTitle,
                    ),

                    Text(city, style: AppTextStyles.helper),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Sektör kartları
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildSectorBox(
                  title: firstSector,
                  location: firstLocation,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _buildSectorBox(
                  title: secondSector,
                  location: secondLocation,
                  color: AppColors.property,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Text('Veri karşılaştırması', style: AppTextStyles.cardTitle),

          const SizedBox(height: 12),

          _buildComparisonRow(
            title: 'Mevcut rakip',
            firstValue: _formatNumber(firstLocation['supply']),
            secondValue: _formatNumber(secondLocation['supply']),
          ),

          _buildComparisonRow(
            title: 'Beklenen işletme',
            firstValue: _formatNumber(firstLocation['expectedSupply']),
            secondValue: _formatNumber(secondLocation['expectedSupply']),
          ),

          _buildComparisonRow(
            title: 'Arz açığı endeksi',
            firstValue: _formatNumber(firstLocation['gapIndex']),
            secondValue: _formatNumber(secondLocation['gapIndex']),
          ),

          _buildComparisonRow(
            title: 'Çevresel bağlam',
            firstValue: _formatNumber(firstLocation['contextIndex']),
            secondValue: _formatNumber(secondLocation['contextIndex']),
          ),

          _buildComparisonRow(
            title: 'İlgi noktası',
            firstValue: _formatNumber(firstLocation['poiCount']),
            secondValue: _formatNumber(secondLocation['poiCount']),
          ),

          _buildComparisonRow(
            title: 'Eşleşen ilan',
            firstValue: _formatNumber(
              _propertyCount(firstAnalysis, firstLocation),
            ),
            secondValue: _formatNumber(
              _propertyCount(secondAnalysis, secondLocation),
            ),
          ),

          const SizedBox(height: 16),

          // Bilgilendirme
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: partialCoverage
                  ? AppColors.warningSubtle
                  : AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  LucideIcons.info,
                  size: 18,
                  color: partialCoverage
                      ? AppColors.warning
                      : AppColors.primary,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    partialCoverage
                        ? 'Veri kapsamı kısmi. Her sektörün ilk '
                              'önerilen bölgesi gösterilmektedir. '
                              'Puanlar kâr garantisi sunmaz.'
                        : 'Her sektörün ilk önerilen bölgesi '
                              'gösterilmektedir. Puanlar kâr '
                              'garantisi sunmaz.',
                    style: AppTextStyles.helper,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Sektör puan kutusu
  Widget _buildSectorBox({
    required String title,
    required Map<String, dynamic> location,
    required Color color,
  }) {
    final rawScore = double.tryParse(location['score']?.toString() ?? '');

    final score =
        rawScore != null &&
            rawScore.isFinite &&
            rawScore >= 0 &&
            rawScore <= 100
        ? rawScore
        : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.cardTitle.copyWith(color: color)),

          const SizedBox(height: 6),

          Text(
            location['name']?.toString() ?? 'Bölge belirtilmedi',
            style: AppTextStyles.helper,
          ),

          const SizedBox(height: 16),

          Text(
            _formatNumber(score),
            style: AppTextStyles.score.copyWith(color: color),
          ),

          const SizedBox(height: 4),

          Text('Uygunluk / 100', style: AppTextStyles.helper),

          const SizedBox(height: 10),

          if (score != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: score / 100,
                backgroundColor: AppColors.border,
                color: color,
                minHeight: 7,
              ),
            ),
        ],
      ),
    );
  }

  // Karşılaştırma satırı
  Widget _buildComparisonRow({
    required String title,
    required String firstValue,
    required String secondValue,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Text(title, textAlign: TextAlign.center, style: AppTextStyles.helper),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: Text(
                  firstValue,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              Container(width: 1, height: 22, color: AppColors.border),

              Expanded(
                child: Text(
                  secondValue,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: AppColors.property,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
