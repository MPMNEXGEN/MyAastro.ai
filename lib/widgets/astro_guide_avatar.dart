import 'package:flutter/material.dart';

class AstroGuideAvatar extends StatelessWidget {
  final double size;
  final bool showGlow;

  const AstroGuideAvatar({super.key, this.size = 96, this.showGlow = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFE6BA),
        boxShadow: showGlow
            ? const [
                BoxShadow(
                  color: Color(0x44E6A93B),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: CustomPaint(
          painter: _AstroGuidePainter(),
          size: Size.square(size),
        ),
      ),
    );
  }
}

class _AstroGuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    canvas.save();
    canvas.scale(scale);

    final background = Paint()..color = const Color(0xFFFFE6BA);
    canvas.drawCircle(const Offset(50, 50), 50, background);

    final halo = Paint()
      ..color = const Color(0xFFFFF7E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(const Offset(50, 49), 42, halo);

    final robe = Paint()..color = const Color(0xFF3C2858);
    final robePath = Path()
      ..moveTo(9, 103)
      ..quadraticBezierTo(13, 76, 32, 72)
      ..lineTo(68, 72)
      ..quadraticBezierTo(88, 78, 92, 103)
      ..close();
    canvas.drawPath(robePath, robe);

    final collar = Paint()..color = const Color(0xFFFFB742);
    final collarPath = Path()
      ..moveTo(37, 73)
      ..lineTo(50, 91)
      ..lineTo(64, 73)
      ..lineTo(58, 69)
      ..lineTo(50, 78)
      ..lineTo(42, 69)
      ..close();
    canvas.drawPath(collarPath, collar);

    final neck = Paint()..color = const Color(0xFFB96F49);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(43, 60, 14, 19), const Radius.circular(6)),
      neck,
    );

    final face = Paint()..color = const Color(0xFFD99366);
    canvas.drawOval(const Rect.fromLTWH(29, 22, 42, 48), face);

    final ear = Paint()..color = const Color(0xFFC47A55);
    canvas.drawCircle(const Offset(29, 48), 5, ear);
    canvas.drawCircle(const Offset(71, 48), 5, ear);

    final turban = Paint()..color = const Color(0xFF6D4A91);
    final turbanPath = Path()
      ..moveTo(27, 39)
      ..quadraticBezierTo(23, 12, 50, 12)
      ..quadraticBezierTo(78, 13, 74, 39)
      ..quadraticBezierTo(62, 32, 50, 34)
      ..quadraticBezierTo(38, 32, 27, 39)
      ..close();
    canvas.drawPath(turbanPath, turban);

    final turbanFold = Paint()
      ..color = const Color(0xFF9370B7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
        const Rect.fromLTWH(34, 17, 33, 20), 3.35, 2.8, false, turbanFold);
    canvas.drawCircle(
        const Offset(50, 28), 3.2, Paint()..color = const Color(0xFFFFC95C));

    final eyes = Paint()
      ..color = const Color(0xFF39251F)
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(38, 47), const Offset(43, 47), eyes);
    canvas.drawLine(const Offset(57, 47), const Offset(62, 47), eyes);

    final brow = Paint()
      ..color = const Color(0xFF704330)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(37, 42), const Offset(44, 41), brow);
    canvas.drawLine(const Offset(56, 41), const Offset(63, 42), brow);

    final nose = Paint()
      ..color = const Color(0xFFB76D4B)
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(50, 47), const Offset(48, 55), nose);
    canvas.drawLine(const Offset(48, 55), const Offset(52, 56), nose);

    final moustache = Paint()
      ..color = const Color(0xFF57392D)
      ..style = PaintingStyle.fill;
    final moustachePath = Path()
      ..moveTo(39, 57)
      ..quadraticBezierTo(45, 53, 50, 57)
      ..quadraticBezierTo(55, 53, 61, 57)
      ..quadraticBezierTo(57, 64, 51, 61)
      ..quadraticBezierTo(45, 64, 39, 57)
      ..close();
    canvas.drawPath(moustachePath, moustache);

    final starPaint = Paint()..color = const Color(0xFFFFB742);
    canvas.drawCircle(const Offset(17, 28), 2, starPaint);
    canvas.drawCircle(const Offset(82, 54), 1.8, starPaint);
    canvas.drawCircle(const Offset(78, 23), 1.4, starPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
