import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';

/// Logo vektor orisinal Dapurku: buku resep terbuka dengan dua daun sage.
/// Selaras 1:1 dengan ikon launcher Android (mipmap & adaptive icon).
class DapurkuLogo extends StatelessWidget {
  final double size;
  final bool tampilkanBingkai;

  const DapurkuLogo({
    super.key,
    this.size = 40,
    this.tampilkanBingkai = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DapurkuLogoPainter(tampilkanBingkai: tampilkanBingkai),
      ),
    );
  }
}

class _DapurkuLogoPainter extends CustomPainter {
  final bool tampilkanBingkai;

  _DapurkuLogoPainter({required this.tampilkanBingkai});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 108.0;
    Offset p(double x, double y) => Offset(x * s, y * s);

    if (tampilkanBingkai) {
      final badgeRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(2 * s, 2 * s, 104 * s, 104 * s),
        Radius.circular(25 * s),
      );
      canvas.drawRRect(badgeRect, Paint()..color = AppColors.background);
      canvas.drawRRect(
        badgeRect,
        Paint()
          ..color = AppColors.garis
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2 * s,
      );
    }

    // Lingkaran latar sage lembut
    canvas.drawCircle(p(54, 54), 37.5 * s, Paint()..color = AppColors.sageMuda);

    // Daun kiri kecil (sage lembut)
    final leftLeaf = Path()
      ..moveTo(53.5 * s, 47.5 * s)
      ..cubicTo(44.5 * s, 46.5 * s, 40 * s, 39.5 * s, 41 * s, 31 * s)
      ..cubicTo(48.5 * s, 32.5 * s, 53.2 * s, 39.5 * s, 53.5 * s, 47.5 * s)
      ..close();
    canvas.drawPath(leftLeaf, Paint()..color = AppColors.sageAccent);

    // Daun kanan utama (sage dalam)
    final rightLeaf = Path()
      ..moveTo(54 * s, 48 * s)
      ..cubicTo(53 * s, 36.5 * s, 59.5 * s, 26 * s, 70.5 * s, 24 * s)
      ..cubicTo(71 * s, 36 * s, 64.5 * s, 45.5 * s, 54 * s, 48 * s)
      ..close();
    canvas.drawPath(rightLeaf, Paint()..color = AppColors.sage);

    // Tulang daun halus
    final veinRight = Path()
      ..moveTo(54.6 * s, 46.4 * s)
      ..cubicTo(58 * s, 39.5 * s, 62.5 * s, 33.5 * s, 66.8 * s, 28.8 * s);
    canvas.drawPath(
      veinRight,
      Paint()
        ..color = AppColors.background
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * s
        ..strokeCap = StrokeCap.round,
    );

    final veinLeft = Path()
      ..moveTo(52.2 * s, 45.8 * s)
      ..cubicTo(49 * s, 42 * s, 46.2 * s, 38.2 * s, 43.8 * s, 34.8 * s);
    canvas.drawPath(
      veinLeft,
      Paint()
        ..color = AppColors.background
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0 * s
        ..strokeCap = StrokeCap.round,
    );

    // Sampul buku resep terbuka (terracotta)
    final cover = Path()
      ..moveTo(21.5 * s, 51 * s)
      ..lineTo(21.5 * s, 69.5 * s)
      ..cubicTo(21.5 * s, 72.5 * s, 23.5 * s, 74.2 * s, 29.5 * s, 74.2 * s)
      ..cubicTo(39.5 * s, 74.2 * s, 47.5 * s, 74.2 * s, 54 * s, 77.8 * s)
      ..cubicTo(60.5 * s, 74.2 * s, 68.5 * s, 74.2 * s, 78.5 * s, 74.2 * s)
      ..cubicTo(84.5 * s, 74.2 * s, 86.5 * s, 72.5 * s, 86.5 * s, 69.5 * s)
      ..lineTo(86.5 * s, 51 * s)
      ..cubicTo(86.5 * s, 48.2 * s, 84.8 * s, 46.8 * s, 80 * s, 47.2 * s)
      ..lineTo(54 * s, 53.2 * s)
      ..lineTo(28 * s, 47.2 * s)
      ..cubicTo(23.2 * s, 46.8 * s, 21.5 * s, 48.2 * s, 21.5 * s, 51 * s)
      ..close();
    canvas.drawPath(cover, Paint()..color = AppColors.terracotta);

    // Halaman buku terbuka (putih hangat)
    final pages = Path()
      ..moveTo(26 * s, 45.8 * s)
      ..lineTo(26 * s, 66.2 * s)
      ..cubicTo(26 * s, 68 * s, 27.6 * s, 69 * s, 32 * s, 69 * s)
      ..cubicTo(41 * s, 69 * s, 48.5 * s, 69 * s, 54 * s, 72.8 * s)
      ..cubicTo(59.5 * s, 69 * s, 67 * s, 69 * s, 76 * s, 69 * s)
      ..cubicTo(80.4 * s, 69 * s, 82 * s, 68 * s, 82 * s, 66.2 * s)
      ..lineTo(82 * s, 45.8 * s)
      ..cubicTo(71 * s, 42.8 * s, 61 * s, 45.2 * s, 54 * s, 50.8 * s)
      ..cubicTo(47 * s, 45.2 * s, 37 * s, 42.8 * s, 26 * s, 45.8 * s)
      ..close();
    canvas.drawPath(pages, Paint()..color = AppColors.surface);

    // Garis lipatan tengah
    canvas.drawLine(
      p(54, 50.8),
      p(54, 72.4),
      Paint()
        ..color = const Color(0xFFECE5DC)
        ..strokeWidth = 1.4 * s,
    );

    // Garis teks resep minimalis
    final linePaint = Paint()
      ..color = const Color(0xFFDFD6CB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round;

    final leftLines = Path()
      ..moveTo(32 * s, 52.2 * s)
      ..cubicTo(37.5 * s, 51.8 * s, 43.5 * s, 52.5 * s, 48.2 * s, 54.6 * s)
      ..moveTo(32 * s, 58.6 * s)
      ..cubicTo(37.5 * s, 58.2 * s, 43.5 * s, 59.0 * s, 48.2 * s, 61.0 * s)
      ..moveTo(32 * s, 64.2 * s)
      ..cubicTo(36 * s, 63.9 * s, 40 * s, 64.2 * s, 43.5 * s, 65.2 * s);
    canvas.drawPath(leftLines, linePaint);

    final rightLines = Path()
      ..moveTo(76 * s, 52.2 * s)
      ..cubicTo(70.5 * s, 51.8 * s, 64.5 * s, 52.5 * s, 59.8 * s, 54.6 * s)
      ..moveTo(76 * s, 58.6 * s)
      ..cubicTo(70.5 * s, 58.2 * s, 64.5 * s, 59.0 * s, 59.8 * s, 61.0 * s)
      ..moveTo(76 * s, 64.2 * s)
      ..cubicTo(72 * s, 63.9 * s, 68 * s, 64.2 * s, 64.5 * s, 65.2 * s);
    canvas.drawPath(rightLines, linePaint);
  }

  @override
  bool shouldRepaint(covariant _DapurkuLogoPainter oldDelegate) =>
      oldDelegate.tampilkanBingkai != tampilkanBingkai;
}
