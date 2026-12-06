import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum TandemGlyph { explore, matches, sessions, profile, credits, notifications }

class TandemIcon extends StatelessWidget {
  const TandemIcon(
    this.glyph, {
    super.key,
    required this.color,
    required this.size,
  });

  final TandemGlyph glyph;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _GlyphPainter(glyph, color),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color);

  final TandemGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    switch (glyph) {
      case TandemGlyph.explore:
        final globe = Rect.fromCircle(
          center: const Offset(11, 11),
          radius: 9.5,
        );
        canvas.drawArc(globe, math.pi * .52, math.pi * 1.48, false, stroke);
        canvas.drawLine(const Offset(1.5, 11), const Offset(20.5, 11), stroke);
        canvas.drawPath(
          Path()
            ..moveTo(11, 1.5)
            ..cubicTo(5, 3.5, 5, 18, 10.5, 20.5)
            ..moveTo(11, 1.5)
            ..quadraticBezierTo(15, 4, 15, 11),
          stroke,
        );
        canvas.drawCircle(const Offset(16.8, 16.9), 3.2, stroke);
        canvas.drawLine(
          const Offset(19.2, 19.3),
          const Offset(22.2, 22.3),
          stroke,
        );
      case TandemGlyph.matches:
        canvas.drawPath(
          Path()
            ..moveTo(9.8, 3.5)
            ..lineTo(3, 3.5)
            ..quadraticBezierTo(1.8, 3.5, 1.8, 5)
            ..lineTo(1.8, 19)
            ..quadraticBezierTo(1.8, 20.5, 3, 20.5)
            ..lineTo(9.8, 20.5)
            ..lineTo(9.8, 14.4)
            ..cubicTo(13.1, 14.4, 13.1, 9.6, 9.8, 9.6)
            ..close()
            ..moveTo(13.9, 3.5)
            ..lineTo(21, 3.5)
            ..quadraticBezierTo(22.2, 3.5, 22.2, 5)
            ..lineTo(22.2, 19)
            ..quadraticBezierTo(22.2, 20.5, 21, 20.5)
            ..lineTo(13.9, 20.5)
            ..lineTo(13.9, 14.5)
            ..cubicTo(17.3, 14.5, 17.3, 9.5, 13.9, 9.5)
            ..close(),
          stroke,
        );
      case TandemGlyph.sessions:
        canvas.drawCircle(const Offset(12, 4.1), 2.35, stroke);
        canvas.drawCircle(const Offset(5.2, 16.1), 2.45, stroke);
        canvas.drawCircle(const Offset(18.8, 16.1), 2.45, stroke);
        canvas.drawPath(
          Path()
            ..moveTo(7.1, 6.5)
            ..quadraticBezierTo(5, 8.6, 5, 11.9)
            ..moveTo(16.9, 6.5)
            ..quadraticBezierTo(19, 8.6, 19, 11.9)
            ..moveTo(9.5, 18.3)
            ..quadraticBezierTo(12, 19.6, 14.5, 18.3)
            ..moveTo(2.1, 21.7)
            ..cubicTo(3.3, 18.9, 7.1, 18.9, 8.3, 21.7)
            ..moveTo(15.7, 21.7)
            ..cubicTo(16.9, 18.9, 20.7, 18.9, 21.9, 21.7),
          stroke,
        );
      case TandemGlyph.profile:
        canvas.drawCircle(const Offset(12, 12), 10, stroke);
        canvas.drawCircle(const Offset(12, 9.2), 3.8, fill);
        canvas.save();
        canvas.clipPath(
          Path()..addOval(
            Rect.fromCircle(center: const Offset(12, 12), radius: 9.6),
          ),
        );
        canvas.drawOval(const Rect.fromLTRB(4.4, 14.1, 19.6, 24.2), fill);
        canvas.restore();
      case TandemGlyph.credits:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(14.3, 9.6), radius: 6.8),
          math.pi * 1.18,
          math.pi * 1.05,
          false,
          stroke,
        );
        canvas.drawCircle(const Offset(9.3, 13.2), 6.6, stroke);
        canvas.drawPath(
          Path()
            ..moveTo(7.8, 11.4)
            ..lineTo(9.6, 10.5)
            ..lineTo(9.6, 16)
            ..moveTo(8, 16)
            ..lineTo(11.2, 16),
          stroke,
        );
      case TandemGlyph.notifications:
        canvas.drawPath(
          Path()
            ..moveTo(2.8, 19.7)
            ..lineTo(5.1, 16.8)
            ..lineTo(5.1, 10.6)
            ..cubicTo(5.1, 6.4, 8, 4.3, 10.7, 4.1)
            ..cubicTo(9.4, 8.4, 13.1, 12.1, 18.6, 10.5)
            ..lineTo(18.6, 16.8)
            ..lineTo(21, 19.7)
            ..close(),
          fill,
        );
        canvas.drawOval(const Rect.fromLTRB(9.7, 20.5, 14.1, 22.5), fill);
        canvas.drawCircle(const Offset(16.4, 5.7), 3.6, fill);
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
