import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AreaCard extends StatelessWidget {
  final Map<String, dynamic> location;
  final int index;
  final VoidCallback? onMapPressed;
  final bool isFamily;
  final int radiusM;
  final bool focusSatisfied;

  const AreaCard({
    super.key,
    required this.location,
    required this.index,
    this.onMapPressed,
    this.isFamily = false,
    this.radiusM = 800,
    this.focusSatisfied = true,
  });

  String _formatNumber(dynamic value) {
    final number = num.tryParse(value?.toString() ?? '');

    if (number == null || !number.isFinite) {
      return 'Veri yok';
    }

    return NumberFormat('#,##0.#', 'tr_TR').format(number);
  }

  String _formatDistance(dynamic value) {
    final number = double.tryParse(value?.toString() ?? '');

    if (number == null || !number.isFinite || number < 0) {
      return 'Ölçüm yok';
    }

    if (number >= 1000) {
      return '${_formatNumber(number / 1000)} km';
    }

    return '${_formatNumber(number)} m';
  }

  List<String> _readList(dynamic value) {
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

  Map<String, dynamic> _readMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    return {};
  }

  Future<void> _openSource(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null ||
        uri.host.isEmpty ||
        !['https', 'http'].contains(uri.scheme)) {
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!opened && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Kaynak açılamadı.')));
      }
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Bağlantı açılamadı.')));
    }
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

    final radius =
        int.tryParse(location['radiusM']?.toString() ?? '') ?? radiusM;

    final radiusLabel = radius == 1500 ? '1,5 km' : '$radius m';

    final evidence = _readMap(location['evidence']);

    final competition = _readMap(location['competition']);

    final access = _readMap(location['access']);

    final businessFit = _readMap(location['businessFit']);

    final districtStats = _readMap(location['districtStats']);

    final reasons = _readList(location['reasons']);

    final opportunities = _readList(location['opportunities']);

    final risks = _readList(location['risks']);

    final isAlternative = location['selection'] == 'property_alternative';

    final partialCoverage = location['coverage'] == 'partial';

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
          // BÖLGE BAŞLIĞI
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(14),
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

          const SizedBox(height: 16),

          // DURUM ROZETLERİ
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildBadge(
                radiusLabel,
                AppColors.primary,
                AppColors.primarySubtle,
              ),

              if (isFamily)
                _buildBadge(
                  'Aile ve yaşam',
                  AppColors.primary,
                  AppColors.primarySubtle,
                ),

              if (partialCoverage)
                _buildBadge(
                  'Kısmi veri',
                  AppColors.warning,
                  AppColors.warningSubtle,
                ),

              if (isAlternative)
                _buildBadge(
                  'Taşınmaza yakın alternatif',
                  AppColors.info,
                  AppColors.infoSubtle,
                ),

              if (!focusSatisfied)
                _buildBadge(
                  'Yakınlık tercihi karşılanmadı',
                  AppColors.warning,
                  AppColors.warningSubtle,
                ),
            ],
          ),

          const SizedBox(height: 20),

          // UYGUNLUK PUANI
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                isFamily ? 'Yaşam uygunluğu' : 'Uygunluk puanı',
                style: AppTextStyles.label,
              ),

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

          // AİLE VE YAŞAM PROFİLİ
          if (isFamily) ...[
            _buildSectionTitle('Yaşam olanakları', LucideIcons.heart),

            const SizedBox(height: 12),

            _buildStatRow(
              'Okul',
              evidence['school'],
              LucideIcons.graduationCap,
              'Park',
              evidence['park'],
              LucideIcons.trees,
            ),

            const SizedBox(height: 12),

            _buildStatRow(
              'Hastane',
              evidence['hospital'],
              LucideIcons.hospital,
              'Eczane',
              evidence['pharmacy'],
              LucideIcons.pill,
            ),

            const SizedBox(height: 12),

            _buildStatRow(
              'Market',
              evidence['market'],
              LucideIcons.shoppingCart,
              'Oyun alanı',
              evidence['playground'],
              LucideIcons.baby,
            ),

            const SizedBox(height: 12),

            _buildStatRow(
              'Anaokulu',
              evidence['kindergarten'],
              LucideIcons.school,
              'Klinik',
              evidence['clinic'],
              LucideIcons.stethoscope,
            ),
          ],

          // GİRİŞİMCİ VE İŞLETME PROFİLİ
          if (!isFamily) ...[
            _buildStatRow(
              '$radiusLabel içinde rakip',
              location['supply'],
              LucideIcons.store,
              'Beklenen işletme',
              location['expectedSupply'],
              LucideIcons.chartColumn,
            ),

            const SizedBox(height: 12),

            _buildStatRow(
              'İl ortalaması',
              competition['cityAverage'],
              LucideIcons.building2,
              'İlgi noktası',
              location['poiCount'],
              LucideIcons.mapPin,
            ),

            const SizedBox(height: 16),

            if (location['gapSignal'] == 'below_peers')
              _buildNotice(
                'Benzer bölgelere göre daha az işletme '
                'kaydı bulunuyor. Talep sahada doğrulanmalı.',
                AppColors.success,
                AppColors.successSubtle,
              ),

            if (location['gapSignal'] == 'not_established')
              _buildNotice(
                'Bu bölgede arz açığı olduğunu söylemek '
                'için yeterli kanıt bulunmuyor.',
                AppColors.warning,
                AppColors.warningSubtle,
              ),

            if (competition.isNotEmpty) ...[
              const SizedBox(height: 16),

              _buildExpandableSection(
                title: 'Detaylı rekabet analizi',
                icon: LucideIcons.chartColumn,
                children: [
                  _buildDetailRow(
                    '300 m içindeki rakipler',
                    _formatNumber(competition['rivalCount300']),
                  ),

                  _buildDetailRow(
                    '800 m içindeki rakipler',
                    _formatNumber(competition['rivalCount800']),
                  ),

                  _buildDetailRow(
                    '1,5 km içindeki rakipler',
                    _formatNumber(competition['rivalCount1500']),
                  ),

                  _buildDetailRow(
                    'En yakın rakip',
                    _formatDistance(competition['nearestM']),
                  ),

                  _buildDetailRow(
                    'Arz açığı endeksi',
                    _formatNumber(location['gapIndex']),
                  ),

                  _buildDetailRow(
                    'Çevresel bağlam',
                    _formatNumber(location['contextIndex']),
                  ),

                  if (competition['clusterPct'] != null)
                    _buildDetailRow(
                      'Rakip kümelenmesi',
                      '%${_formatNumber(competition['clusterPct'])}',
                    ),

                  const SizedBox(height: 8),

                  Text(
                    'Mesafe halkaları iç içedir. '
                    'Rakip sayıları toplanmaz.',
                    style: AppTextStyles.helper,
                  ),
                ],
              ),
            ],
          ],

          // ULAŞIM VE ERİŞİLEBİLİRLİK
          if (access.isNotEmpty) ...[
            const SizedBox(height: 16),

            _buildExpandableSection(
              title: 'Ulaşım ve erişilebilirlik',
              icon: LucideIcons.bus,
              children: [
                _buildDetailRow(
                  'Toplu taşıma',
                  _formatDistance(access['transitM']),
                ),

                _buildDetailRow(
                  'Ulaşım noktası',
                  _formatNumber(access['transitCount']),
                ),

                _buildDetailRow('Otopark', _formatDistance(access['parkingM'])),

                _buildDetailRow(
                  'Ana yol',
                  _formatDistance(access['mainRoadM']),
                ),

                _buildDetailRow(
                  'Yaya geçidi',
                  _formatDistance(access['crossingM']),
                ),

                _buildDetailRow(
                  'Servis yolu',
                  _formatDistance(access['serviceRoadM']),
                ),

                if (!isFamily)
                  _buildDetailRow(
                    'Dönüş noktası',
                    _formatDistance(access['turningCircleM']),
                  ),

                if (districtStats['population'] != null)
                  _buildDetailRow(
                    'İlçe nüfusu',
                    _formatNumber(districtStats['population']),
                  ),

                const SizedBox(height: 8),

                Text(
                  'Mesafeler kuş uçuşudur. Ölçüm yok '
                  'ifadesi 3 km içerisinde kayıt '
                  'bulunmadığını gösterir.',
                  style: AppTextStyles.helper,
                ),
              ],
            ),
          ],

          // NEDEN BU BÖLGE?
          if (reasons.isNotEmpty) ...[
            const SizedBox(height: 20),

            _buildInformationSection(
              title: 'Neden burası?',
              items: reasons,
              icon: LucideIcons.lightbulb,
              color: AppColors.primary,
            ),
          ],

          // FIRSATLAR
          if (opportunities.isNotEmpty) ...[
            const SizedBox(height: 16),

            _buildInformationSection(
              title: isFamily ? 'Yaşam avantajları' : 'Fırsatlar',
              items: opportunities,
              icon: LucideIcons.circleCheck,
              color: AppColors.opportunity,
            ),
          ],

          // RİSKLER
          if (risks.isNotEmpty) ...[
            const SizedBox(height: 16),

            _buildInformationSection(
              title: 'Dikkat edilmesi gerekenler',
              items: risks,
              icon: LucideIcons.triangleAlert,
              color: AppColors.risk,
            ),
          ],

          // İŞLETME VE RUHSAT KOŞULLARI
          if (!isFamily && businessFit.isNotEmpty) ...[
            const SizedBox(height: 16),

            _buildBusinessFit(context, businessFit),
          ],

          // HARİTADA GÖRÜNTÜLE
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

  // ROZETLER

  Widget _buildBadge(String text, Color color, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: AppTextStyles.label.copyWith(color: color)),
    );
  }

  // BÖLÜM BAŞLIĞI

  Widget _buildSectionTitle(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),

        const SizedBox(width: 8),

        Expanded(child: Text(text, style: AppTextStyles.cardTitle)),
      ],
    );
  }

  // İKİLİ İSTATİSTİKLER

  Widget _buildStatRow(
    String firstTitle,
    dynamic firstValue,
    IconData firstIcon,
    String secondTitle,
    dynamic secondValue,
    IconData secondIcon,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildStatistic(
            icon: firstIcon,
            title: firstTitle,
            value: _formatNumber(firstValue),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _buildStatistic(
            icon: secondIcon,
            title: secondTitle,
            value: _formatNumber(secondValue),
          ),
        ),
      ],
    );
  }

  Widget _buildStatistic({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      width: double.infinity,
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

  // AÇILIR KAPANIR DETAYLAR

  Widget _buildExpandableSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        leading: Icon(icon, color: AppColors.primary, size: 20),
        title: Text(
          title,
          style: AppTextStyles.label.copyWith(fontWeight: FontWeight.w600),
        ),
        children: children,
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: Text(label, style: AppTextStyles.helper)),

          const SizedBox(width: 8),

          Expanded(
            flex: 2,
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

  // BİLGİ KUTUSU

  Widget _buildNotice(String text, Color color, Color background) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.info, color: color, size: 18),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              text,
              style: AppTextStyles.helper.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  // FIRSAT VE RİSK LİSTELERİ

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

  // RUHSAT VE İŞLETME KOŞULLARI

  Widget _buildBusinessFit(
    BuildContext context,
    Map<String, dynamic> businessFit,
  ) {
    final requirements = businessFit['requirements'];

    final operations = _readList(businessFit['operations']);

    final fieldChecks = _readList(businessFit['field']);

    return _buildExpandableSection(
      title: 'İşletme ve ruhsat koşulları',
      icon: LucideIcons.clipboardList,
      children: [
        _buildNotice(
          'Bu bilgiler ön inceleme amaçlıdır. '
          'Ruhsat uygunluğu ilgili kurumdan '
          'ayrıca doğrulanmalıdır.',
          AppColors.warning,
          AppColors.warningSubtle,
        ),

        if (requirements is List)
          ...requirements.whereType<Map<String, dynamic>>().map((requirement) {
            final source = _readMap(requirement['source']);

            final url = source['url']?.toString() ?? '';

            final label = requirement['label']?.toString() ?? '';

            return Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.body),

                  if (url.isNotEmpty)
                    TextButton.icon(
                      onPressed: () {
                        _openSource(context, url);
                      },
                      icon: const Icon(LucideIcons.externalLink, size: 16),
                      label: const Text('Kaynağı incele'),
                    ),
                ],
              ),
            );
          }),

        if (operations.isNotEmpty) ...[
          const SizedBox(height: 16),

          _buildInformationSection(
            title: 'İşletme gereksinimleri',
            items: operations,
            icon: LucideIcons.circleCheck,
            color: AppColors.primary,
          ),
        ],

        if (fieldChecks.isNotEmpty) ...[
          const SizedBox(height: 16),

          _buildInformationSection(
            title: 'Saha kontrolleri',
            items: fieldChecks,
            icon: LucideIcons.mapPin,
            color: AppColors.primary,
          ),
        ],
      ],
    );
  }
}
