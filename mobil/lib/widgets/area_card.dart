import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AreaCard extends StatelessWidget {
  final Map<String, dynamic> location;
  final int index;
  final VoidCallback? onMapPressed;

  const AreaCard({
    super.key,
    required this.location,
    required this.index,
    this.onMapPressed,
  });

  String _formatNumber(dynamic value) {
    if (value == null) return 'Veri yok';

    final number = num.tryParse(value.toString());

    if (number == null) return 'Veri yok';

    return NumberFormat('#,##0.#', 'tr_TR').format(number);
  }

  List<String> _readList(dynamic value) {
    if (value == null) return [];

    if (value is List) {
      return value
          .whereType<String>()
          .where((item) => item.trim().isNotEmpty)
          .toList();
    }

    if (value is String && value.trim().isNotEmpty) {
      return [value];
    }

    return [];
  }

  @override
  Widget build(BuildContext context) {
    final name = location['name']?.toString() ?? 'Bölge belirtilmedi';

    final district = location['district']?.toString() ?? 'İlçe belirtilmedi';

    final rawScore = double.tryParse(location['score']?.toString() ?? '');

    final score =
        rawScore != null &&
            rawScore.isFinite &&
            rawScore >= 0 &&
            rawScore <= 100
        ? rawScore
        : null;

    final supply = _formatNumber(location['supply']);

    final expectedSupply = _formatNumber(location['expectedSupply']);

    final reasons = _readList(location['reasons']);

    final opportunities = _readList(location['opportunities']);

    final risks = _readList(location['risks']);

    final isAlternative = location['selection'] == 'property_alternative';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bölge başlığı
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  (index + 1).toString().padLeft(2, '0'),
                  style: AppTextStyles.cardTitle.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTextStyles.cardTitle),

                    const SizedBox(height: 4),

                    Text(district, style: AppTextStyles.helper),
                  ],
                ),
              ),

              const Icon(
                LucideIcons.mapPin,
                color: AppColors.primary,
                size: 22,
              ),
            ],
          ),

          if (isAlternative) ...[
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.infoSubtle,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Taşınmaza yakın alternatif',
                style: AppTextStyles.label.copyWith(color: AppColors.info),
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Uygunluk puanı
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Uygunluk puanı', style: AppTextStyles.label),

              Text(
                score == null ? 'Veri yok' : '${_formatNumber(score)}/100',
                style: AppTextStyles.score,
              ),
            ],
          ),

          if (score != null) ...[
            const SizedBox(height: 10),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: score / 100,
                minHeight: 8,
                backgroundColor: AppColors.border,
                color: AppColors.primary,
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Rakip istatistikleri
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildStatistic(
                  icon: LucideIcons.store,
                  title: '800 m içinde rakip',
                  value: supply,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _buildStatistic(
                  icon: LucideIcons.chartColumn,
                  title: 'Beklenen işletme',
                  value: expectedSupply,
                ),
              ),
            ],
          ),

          if (reasons.isNotEmpty) ...[
            const SizedBox(height: 20),

            _buildInformationSection(
              title: 'Neden burası?',
              items: reasons,
              icon: LucideIcons.lightbulb,
              color: AppColors.primary,
            ),
          ],

          if (opportunities.isNotEmpty) ...[
            const SizedBox(height: 16),

            _buildInformationSection(
              title: 'Fırsatlar',
              items: opportunities,
              icon: LucideIcons.circleCheck,
              color: AppColors.opportunity,
            ),
          ],

          if (risks.isNotEmpty) ...[
            const SizedBox(height: 16),

            _buildInformationSection(
              title: 'Riskler',
              items: risks,
              icon: LucideIcons.triangleAlert,
              color: AppColors.risk,
            ),
          ],

          // Harita bağlantısı
          if (onMapPressed != null) ...[
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onMapPressed,
                icon: const Icon(LucideIcons.map, size: 20),
                label: const Text('Haritada görüntüle'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatistic({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),

          const SizedBox(height: 8),

          Text(
            value,
            style: AppTextStyles.sectionTitle.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 4),

          Text(title, style: AppTextStyles.helper),
        ],
      ),
    );
  }

  Widget _buildInformationSection({
    required String title,
    required List<String> items,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.label.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 8),

        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: 18),

                const SizedBox(width: 8),

                Expanded(child: Text(item, style: AppTextStyles.helper)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
