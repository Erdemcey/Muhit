import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class PropertyCard extends StatelessWidget {
  final Map<String, dynamic> property;

  const PropertyCard({super.key, required this.property});

  String _text(String key) {
    return property[key]?.toString().trim() ?? '';
  }

  num? _number(String key) {
    return num.tryParse(_text(key));
  }

  String _money(num value) {
    return "${NumberFormat('#,##0.##', 'tr_TR').format(value)} TL";
  }

  String _deadline() {
    final raw = _text('expiresAt');
    final date = DateTime.tryParse(raw);

    if (date == null) return '';

    if (raw.length == 10) {
      return DateFormat('dd.MM.yyyy').format(date);
    }

    // Türkiye saati UTC+3
    final tr = date.isUtc ? date.add(const Duration(hours: 3)) : date;

    return "${DateFormat('dd.MM.yyyy • HH:mm').format(tr)} (TSİ)";
  }

  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(_text('url'));

    try {
      if (uri != null &&
          uri.host.isNotEmpty &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // Tarayıcı açılamazsa kullanıcıya bilgi ver.
    }

    if (!context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('İlan bağlantısı açılamadı.')));
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    final auction = _text('priceType') == 'auction_estimate';

    final annual = _text('period') == 'year';

    final monthly = _text('unit') == 'TRY/month';

    final amount = _number('amountTRY');
    final price = _number('priceTRY');
    final area = _number('areaM2');

    final deadline = _deadline();

    final address = [
      _text('district'),
      _text('address'),
    ].where((s) => s.isNotEmpty).join(' · ');

    final approx =
        _text('match') == 'approximate' || _text('precision') == 'street';

    final raw = property['risks'];

    final risks = raw is List
        ? raw.whereType<String>().where((s) => s.trim().isNotEmpty).toList()
        : <String>[];

    final kind = switch (_text('kind')) {
      'shop' => 'İş yeri',
      'home' => 'Konut',
      _ => 'Taşınmaz',
    };

    final cutoff = switch (_text('cutoffType')) {
      'application' => 'Son başvuru',
      'auction' => 'İhale tarihi',
      _ => 'Son tarih',
    };

    final label = auction ? 'İhale muhammen bedeli' : 'İlan bedeli';

    final period = annual ? 'yıl' : (_text('period') == 'month' ? 'ay' : '');

    final priceUnit = amount != null ? period : (monthly ? 'ay' : '');

    final mainPrice = amount ?? price;

    Widget detail(IconData icon, String title, String value) {
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 19, color: primary),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodySmall),

                  const SizedBox(height: 3),

                  Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0E8EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // İlan başlığı
          Row(
            children: [
              const Icon(Icons.apartment_rounded, color: Color(0xFF7541D6)),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  auction ? '$kind ihalesi' : '$kind ilanı',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),

          // Konum bilgisi
          if (address.isNotEmpty)
            detail(
              Icons.place_outlined,
              approx ? 'Yaklaşık adres' : 'Adres',
              address,
            ),

          if (approx)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Kapı konumu doğrulanmadı.',
                style: TextStyle(color: Color(0xFFA14609), fontSize: 13),
              ),
            ),

          // Fiyat bilgileri
          if (mainPrice != null) ...[
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: primary.withAlpha(18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label),

                  const SizedBox(height: 4),

                  Text(
                    _money(mainPrice) +
                        (priceUnit.isEmpty ? '' : ' / $priceUnit'),
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),

                  // API aylık karşılığı zaten hesaplıyor.
                  if (annual && amount != null && monthly && price != null) ...[
                    const Divider(height: 20),

                    const Text('Aylık karşılığı'),

                    Text(
                      _money(price),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // Başvuru tarihi ve saati
          if (deadline.isNotEmpty)
            detail(Icons.event_outlined, cutoff, deadline),

          // Kullanım alanı
          if (area != null)
            detail(
              Icons.straighten,
              'Kullanım alanı',
              "${NumberFormat('#,##0.##', 'tr_TR').format(area)} m²",
            ),

          // Resmî kaynak
          if (_text('source').isNotEmpty)
            detail(
              Icons.account_balance_outlined,
              'İlan kaynağı',
              _text('source'),
            ),

          // Risk ve uyarılar
          if (risks.isNotEmpty || auction) ...[
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF6ED),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dikkat edilmesi gerekenler',
                    style: TextStyle(
                      color: Color(0xFF974008),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  if (auction && !risks.any((s) => s.contains('kesin fiyat')))
                    const Text(
                      '• Muhammen bedel tahminidir. '
                      'Kesin tutar ihalede belirlenir.',
                    ),

                  for (final risk in risks)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        '• $risk',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                ],
              ),
            ),
          ],

          // İlan bağlantısı
          if (_text('url').isNotEmpty) ...[
            const SizedBox(height: 14),

            FilledButton.icon(
              onPressed: () => _open(context),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text('İlanı aç'),
            ),
          ],
        ],
      ),
    );
  }
}
