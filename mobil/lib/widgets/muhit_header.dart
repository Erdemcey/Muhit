import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MuhitHeader extends StatelessWidget {
  final String subtitle;
  final VoidCallback onNewChat;

  const MuhitHeader({
    super.key,
    required this.subtitle,
    required this.onNewChat,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.brand,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              // Orijinal MUHİT logosu
              const CustomPaint(size: Size(38, 42), painter: _MuhitLogo()),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MUHİT-TİN',
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: AppColors.cream,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.mint,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Yeni sohbet butonu
              IconButton(
                tooltip: 'Yeni sohbet',
                onPressed: onNewChat,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.mint.withAlpha(25),
                  foregroundColor: AppColors.mint,
                  minimumSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.edit_square, size: 21),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Karşılama alanı
class MuhitWelcome extends StatelessWidget {
  const MuhitWelcome({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >=
            MediaQuery.textScalerOf(context).scale(24) * 13;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: ColoredBox(
                color: AppColors.primarySubtle,
                child: Stack(
                  children: [
                    // Dekoratif şehir haritası
                    if (wide)
                      const Positioned(
                        top: 0,
                        bottom: 0,
                        right: 0,
                        width: 104,
                        child: CustomPaint(painter: _StreetMap()),
                      ),

                    Padding(
                      padding: EdgeInsets.fromLTRB(18, 20, wide ? 108 : 18, 20),
                      child: const Text.rich(
                        TextSpan(
                          text: 'Doğru muhiti\n',
                          children: [
                            TextSpan(
                              text: 'birlikte bulalım.',
                              style: TextStyle(color: AppColors.opportunity),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: 24,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          color: AppColors.brand,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            const Text(
              'İş fikrini ya da nasıl bir yerde yaşamak istediğini anlat. '
              'Bütçene uygun bölgeleri karşılaştıralım.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}

// Web sitesindeki orijinal logo çizimi
class _MuhitLogo extends CustomPainter {
  const _MuhitLogo();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.scale(size.width / 42, size.height / 46);

    final line = Paint()
      ..color = AppColors.logoMint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Konum işareti
    final pin = Path()
      ..moveTo(21, 43)
      ..cubicTo(17.3, 39.5, 4, 27.7, 4, 18.4)
      ..arcToPoint(const Offset(38, 18.4), radius: const Radius.circular(17))
      ..cubicTo(38, 28, 24.6, 39.6, 21, 43)
      ..close();

    // Şehir silüeti
    final city = Path()
      ..moveTo(11, 24)
      ..lineTo(11, 17)
      ..lineTo(17, 14)
      ..lineTo(17, 29)
      ..moveTo(17, 28)
      ..lineTo(17, 11)
      ..lineTo(24, 8)
      ..lineTo(24, 33)
      ..moveTo(24, 16)
      ..lineTo(31, 19)
      ..lineTo(31, 25);

    canvas.drawPath(pin, line);
    canvas.drawPath(city, line);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_MuhitLogo oldDelegate) => false;
}

// Karşılama kartındaki dekoratif harita
class _StreetMap extends CustomPainter {
  const _StreetMap();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.clipRect(Offset.zero & size);

    canvas.translate(54, size.height / 2);

    canvas.rotate(-0.38);

    final line = Paint()
      ..color = AppColors.opportunity.withAlpha(40)
      ..strokeWidth = 1.5;

    // Sokak çizgileri
    for (var i = -4; i <= 4; i++) {
      final x = i * 23.0;
      final y = i * 17.0;

      canvas.drawLine(Offset(x, -100), Offset(x, 100), line);

      canvas.drawLine(Offset(-100, y), Offset(100, y), line);
    }

    // Ana cadde
    canvas.drawLine(
      const Offset(-70, 70),
      const Offset(70, -70),
      line..strokeWidth = 5,
    );

    // Analiz alanı
    canvas.drawCircle(
      Offset.zero,
      30,
      Paint()..color = AppColors.mint.withAlpha(95),
    );

    canvas.drawCircle(
      Offset.zero,
      30,
      line
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );

    // Konum merkezi
    canvas.drawCircle(Offset.zero, 12, Paint()..color = AppColors.brand);

    canvas.drawCircle(Offset.zero, 5, Paint()..color = AppColors.mint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_StreetMap oldDelegate) => false;
}
