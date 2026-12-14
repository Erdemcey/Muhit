import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class PropertyCard extends StatelessWidget {
  final Map<String, dynamic> property;

  const PropertyCard({super.key, required this.property});

  // Türkçe fiyat biçimlendirme
  String _formatPrice(dynamic value) {
    if (value == null) return 'Fiyat belirtilmedi';

    final price = num.tryParse(value.toString());

    if (price == null || !price.isFinite) {
      return 'Fiyat belirtilmedi';
    }

    return NumberFormat.currency(
      locale: 'tr_TR',
      symbol: 'TL',
      decimalDigits: 2,
      customPattern: '#,##0.00 ¤',
    ).format(price);
  }

  // Metrekare biçimlendirme
  String _formatArea(dynamic value) {
    if (value == null) return 'Belirtilmedi';

    final area = num.tryParse(value.toString());

    if (area == null || !area.isFinite) {
      return 'Belirtilmedi';
    }

    return '${NumberFormat('#,##0.##', 'tr_TR').format(area)} m²';
  }

  // Tarih biçimlendirme
  String _formatDate(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Belirtilmedi';
    }

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    return DateFormat('dd.MM.yyyy').format(date);
  }

  // Fiyat birimi
  String _formatUnit(dynamic value) {
    final unit = value?.toString().trim() ?? '';

    switch (unit.toLowerCase()) {
      case 'try/month':
      case 'month':
      case 'monthly':
      case 'ay':
      case 'aylık':
      case 'tl/ay':
      case 'tl / ay':
        return '/ ay';

      case 'year':
      case 'yearly':
      case 'yıl':
      case 'yıllık':
      case 'tl/yıl':
        return '/ yıl';

      case 'tl':
      case 'try':
      case '':
        return '';

      default:
        return unit;
    }
  }

  // Güvenli ilan bağlantısı
  Uri? _getUrl() {
    final rawUrl = property['url']?.toString().trim();

    if (rawUrl == null || rawUrl.isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(rawUrl);

    if (uri == null ||
        uri.host.isEmpty ||
        !['http', 'https'].contains(uri.scheme)) {
      return null;
    }

    return uri;
  }

  // İlanı cihazın tarayıcısında aç
  Future<void> _openListing(BuildContext context, Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!opened && context.mounted) {
        _showError(context);
      }
    } catch (_) {
      if (context.mounted) {
        _showError(context);
      }
    }
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('İlan bağlantısı açılamadı. Lütfen tekrar deneyin.'),
        backgroundColor: AppColors.error,
      ),
    );
  }

  List<String> _getRisks() {
    final risks = property['risks'];

    if (risks is List) {
      return risks
          .whereType<String>()
          .where((risk) => risk.trim().isNotEmpty)
          .toList();
    }

    if (risks is String && risks.trim().isNotEmpty) {
      return [risks];
    }

    return [];
  }

  @override
  Widget build(BuildContext context) {
    final address = property['address']?.toString() ?? 'Adres belirtilmedi';

    final source = property['source']?.toString() ?? 'Kaynak belirtilmedi';

    final price = _formatPrice(property['priceTRY']);

    final area = _formatArea(property['areaM2']);

    final unit = _formatUnit(property['unit']);

    final expiresAt = _formatDate(property['expiresAt']);

    final isApproximate = property['match'] == 'approximate';

    final risks = _getRisks();

    final url = _getUrl();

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
          // Kart başlığı
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.property.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  LucideIcons.building2,
                  color: AppColors.property,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text('Taşınmaz ilanı', style: AppTextStyles.cardTitle),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Adres bilgisi
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                LucideIcons.mapPin,
                size: 18,
                color: AppColors.textSecondary,
              ),

              const SizedBox(width: 8),

              Expanded(child: Text(address, style: AppTextStyles.body)),
            ],
          ),

          // Yaklaşık konum uyarısı
          if (isApproximate) ...[
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.warningSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.info,
                    size: 18,
                    color: AppColors.warning,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      'Haritada yaklaşık konum gösterilmektedir.',
                      style: AppTextStyles.helper.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Fiyat alanı
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('İlan bedeli', style: AppTextStyles.helper),

                const SizedBox(height: 6),

                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      price,
                      style: AppTextStyles.sectionTitle.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    if (unit.isNotEmpty && price != 'Fiyat belirtilmedi')
                      Text(unit, style: AppTextStyles.helper),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Metrekare
          _buildInfoRow(
            icon: LucideIcons.ruler,
            label: 'Kullanım alanı',
            value: area,
          ),

          const SizedBox(height: 16),

          // Kaynak
          _buildInfoRow(
            icon: LucideIcons.landmark,
            label: 'İlan kaynağı',
            value: source,
          ),

          const SizedBox(height: 16),

          // Son tarih
          _buildInfoRow(
            icon: LucideIcons.calendarDays,
            label: 'Son tarih',
            value: expiresAt,
          ),

          // Riskler
          if (risks.isNotEmpty) ...[
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warningSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.triangleAlert,
                        color: AppColors.risk,
                        size: 18,
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Text(
                          'Dikkat edilmesi gerekenler',
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.risk,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  ...risks.map(
                    (risk) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('• $risk', style: AppTextStyles.helper),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // İlan bağlantısı
          if (url != null) ...[
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openListing(context, url),
                icon: const Icon(LucideIcons.externalLink, size: 20),
                label: const Text('İlanı aç'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Tekrar kullanılabilir bilgi satırı
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.helper),

              const SizedBox(height: 4),

              Text(
                value,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
