import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/ai_astrologer.dart';

class AIAstrologerAvatar extends StatelessWidget {
  final AIAstrologer astrologer;
  final double size;

  const AIAstrologerAvatar(
      {super.key, required this.astrologer, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label:
          '${astrologer.grade} ${astrologer.name}, ${astrologer.domain.label}',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: astrologer.color.withValues(alpha: 0.12),
          border: Border.all(color: astrologer.color.withValues(alpha: 0.22)),
        ),
        child: ClipOval(
          child: CustomPaint(
            painter: _PortraitPainter(astrologer: astrologer),
            size: Size.square(size),
          ),
        ),
      ),
    );
  }
}

class AIAstrologerPortrait extends StatelessWidget {
  final AIAstrologer astrologer;

  const AIAstrologerPortrait({super.key, required this.astrologer});

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _PortraitPainter(astrologer: astrologer),
        size: Size.infinite,
      );
}

class _PortraitPainter extends CustomPainter {
  final AIAstrologer astrologer;

  const _PortraitPainter({required this.astrologer});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    final seed = astrologer.portraitSeed;
    final skinColors = [
      const Color(0xFFB87553),
      const Color(0xFFD0926B),
      const Color(0xFFA8664A),
      const Color(0xFFC47F5C),
      const Color(0xFF965B43),
      const Color(0xFFD6A07B),
    ];
    final skinColor = skinColors[(seed * 7) % skinColors.length];
    final hairColor = astrologer.age >= 62
        ? const Color(0xFFB7B0A4)
        : const Color(0xFF30251F);
    final garmentColor = _garmentColor;
    final backdrop = _backdropColor;
    final background = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [backdrop, const Color(0xFF211B2E)],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100));

    canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 100), background);
    _drawDomainScene(canvas, seed);
    _drawGradeScene(canvas, seed);

    final clothing = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          garmentColor.withValues(alpha: 0.88),
          garmentColor,
          const Color(0xFF282136)
        ],
      ).createShader(const Rect.fromLTWH(4, 68, 92, 38));
    final shoulders = Path()
      ..moveTo(3, 105)
      ..quadraticBezierTo(7, 77, 29, 70)
      ..lineTo(71, 70)
      ..quadraticBezierTo(94, 77, 98, 105)
      ..close();
    canvas.drawPath(shoulders, clothing);
    canvas.drawArc(
      const Rect.fromLTWH(18, 71, 64, 48),
      3.5,
      2.4,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final faceWidth = 36.0 + seed % 5;
    final faceLeft = (100 - faceWidth) / 2;
    final faceTop = 25.0 + seed % 3;
    final faceHeight = 42.0 + seed % 4;
    final faceRect = Rect.fromLTWH(faceLeft, faceTop, faceWidth, faceHeight);
    final hair = Paint()..color = hairColor;

    if (astrologer.gender == AvatarGender.woman) {
      canvas.drawOval(
        Rect.fromLTWH(
            faceLeft - 9, faceTop - 8, faceWidth + 18, faceHeight + 19),
        hair,
      );
      canvas.drawOval(Rect.fromLTWH(faceLeft - 7, faceTop + 23, 9, 36), hair);
      canvas.drawOval(
          Rect.fromLTWH(faceLeft + faceWidth - 2, faceTop + 22, 9, 38), hair);
    } else {
      canvas.drawArc(
        Rect.fromLTWH(faceLeft, faceTop - 6, faceWidth, 26),
        3.1,
        3.1,
        false,
        Paint()
          ..color = hairColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = astrologer.age >= 62 ? 3.5 : 5.5,
      );
    }

    final skin = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          skinColor.withValues(alpha: 0.85),
          skinColor,
          skinColor.withValues(alpha: 0.9)
        ],
      ).createShader(faceRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(43, faceTop + faceHeight - 4, 14, 20),
        Radius.circular(5 + seed % 3),
      ),
      Paint()..color = skinColor,
    );
    canvas.drawOval(faceRect, skin);
    canvas.drawCircle(
        Offset(faceLeft + 1, faceTop + 24), 4, Paint()..color = skinColor);
    canvas.drawCircle(Offset(faceLeft + faceWidth - 1, faceTop + 24), 4,
        Paint()..color = skinColor);

    if (_wearsTurban) _drawTurban(canvas, faceLeft, faceTop, faceWidth);
    if (_wearsScarf) _drawScarf(canvas, faceLeft, faceTop, faceWidth);

    final eyeY = faceTop + faceHeight * 0.47;
    final eyeOffset = 8.0 + seed % 3;
    final eyes = Paint()
      ..color = const Color(0xFF281B19)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(50 - eyeOffset - 2, eyeY),
        Offset(50 - eyeOffset + 3, eyeY), eyes);
    canvas.drawLine(Offset(50 + eyeOffset - 3, eyeY),
        Offset(50 + eyeOffset + 2, eyeY), eyes);
    final brow = Paint()
      ..color = hairColor
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(50 - eyeOffset - 3, eyeY - 4),
        Offset(50 - eyeOffset + 3, eyeY - 5), brow);
    canvas.drawLine(Offset(50 + eyeOffset - 3, eyeY - 5),
        Offset(50 + eyeOffset + 3, eyeY - 4), brow);
    canvas.drawLine(
      Offset(50, eyeY + 1),
      Offset(48.5, eyeY + 9),
      Paint()
        ..color = skinColor.withValues(alpha: 0.7)
        ..strokeWidth = 1.4,
    );
    canvas.drawArc(
      Rect.fromLTWH(45, eyeY + 10, 10, 6),
      0.2,
      2.7,
      false,
      Paint()
        ..color = const Color(0xFF8E4C48)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    if (astrologer.gender == AvatarGender.man) {
      _drawFacialHair(canvas, hair, eyeY);
    }
    if (astrologer.gender == AvatarGender.woman || seed % 3 == 0) {
      canvas.drawCircle(Offset(50, faceTop + 9), 1.7,
          Paint()..color = const Color(0xFFB54346));
    }
    if (seed % 7 == 0) _drawGlasses(canvas, eyeY, eyeOffset);

    final gold = Paint()..color = const Color(0xFFE8BD69);
    final collar = Path()
      ..moveTo(37, 72)
      ..lineTo(50, 88)
      ..lineTo(63, 72)
      ..lineTo(57, 69)
      ..lineTo(50, 78)
      ..lineTo(43, 69)
      ..close();
    canvas.drawPath(collar, gold);
    if (astrologer.gender == AvatarGender.woman) {
      canvas.drawCircle(const Offset(31, 58), 2, gold);
      canvas.drawCircle(const Offset(69, 58), 2, gold);
    }
    if (astrologer.domain == AstrologerDomain.classical) {
      canvas.drawCircle(const Offset(50, 86), 2.3, gold);
    }
    canvas.restore();
  }

  Color get _backdropColor => switch (astrologer.domain) {
        AstrologerDomain.classical => const Color(0xFF6B432F),
        AstrologerDomain.corporate => const Color(0xFF243B52),
        AstrologerDomain.therapeutic => const Color(0xFF526C57),
        AstrologerDomain.cybernetic => const Color(0xFF143F4C),
        AstrologerDomain.quantum => const Color(0xFF29264C),
      };

  Color get _garmentColor => switch (astrologer.grade) {
        'A1' => const Color(0xFF775239),
        'A2' => const Color(0xFF684C42),
        'A3' => const Color(0xFF8A3341),
        'A4' => const Color(0xFF6D527D),
        'A5' => const Color(0xFF886744),
        'A6' => const Color(0xFF557B68),
        _ => astrologer.color,
      };

  bool get _wearsTurban =>
      astrologer.domain == AstrologerDomain.classical &&
      astrologer.gender == AvatarGender.man &&
      astrologer.grade != 'A1' &&
      astrologer.grade != 'A5';

  bool get _wearsScarf =>
      astrologer.domain == AstrologerDomain.classical &&
      astrologer.gender == AvatarGender.woman &&
      astrologer.grade == 'A6';

  void _drawDomainScene(Canvas canvas, int seed) {
    final fineLine = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    switch (astrologer.domain) {
      case AstrologerDomain.classical:
        for (var shelf = 0; shelf < 3; shelf++) {
          final y = 22.0 + shelf * 15;
          canvas.drawLine(Offset(2, y), Offset(20, y), fineLine);
          canvas.drawLine(Offset(80, y), Offset(98, y), fineLine);
          for (var book = 0; book < 3; book++) {
            canvas.drawRect(
                Rect.fromLTWH(4 + book * 5.0, y - 8, 3, 7), fineLine);
            canvas.drawRect(
                Rect.fromLTWH(82 + book * 5.0, y - 8, 3, 7), fineLine);
          }
        }
        break;
      case AstrologerDomain.corporate:
        for (var row = 0; row < 4; row++) {
          canvas.drawLine(
              Offset(3, 20 + row * 9.0), Offset(97, 20 + row * 9.0), fineLine);
        }
        final graph = Path()
          ..moveTo(4, 63)
          ..lineTo(12, 57)
          ..lineTo(18, 59)
          ..lineTo(24, 44)
          ..lineTo(31, 48);
        canvas.drawPath(
            graph,
            Paint()
              ..color = const Color(0xFF78D5C6)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4);
        break;
      case AstrologerDomain.therapeutic:
        canvas.drawCircle(const Offset(50, 43), 46, fineLine);
        for (var leaf = 0; leaf < 3; leaf++) {
          canvas.drawOval(
              Rect.fromCenter(
                  center: Offset(7 + leaf * 5.0, 54 - leaf * 10.0),
                  width: 7,
                  height: 15),
              fineLine);
          canvas.drawOval(
              Rect.fromCenter(
                  center: Offset(93 - leaf * 5.0, 58 - leaf * 10.0),
                  width: 7,
                  height: 15),
              fineLine);
        }
        break;
      case AstrologerDomain.cybernetic:
        final circuit = Paint()
          ..color = const Color(0xFF85E7E6).withValues(alpha: 0.65)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;
        for (var edge = 0; edge < 3; edge++) {
          final y = 25.0 + edge * 12;
          final trace = Path()
            ..moveTo(2, y)
            ..lineTo(12, y)
            ..lineTo(17, y + 5)
            ..lineTo(23, y + 5);
          canvas.drawPath(trace, circuit);
          canvas.drawCircle(
              Offset(23, y + 5), 1.5, Paint()..color = circuit.color);
          canvas.drawLine(Offset(78, y), Offset(98, y), circuit);
        }
        break;
      case AstrologerDomain.quantum:
        canvas.drawOval(const Rect.fromLTWH(1, 17, 98, 57), fineLine);
        canvas.drawOval(const Rect.fromLTWH(9, 7, 82, 78), fineLine);
        for (var star = 0; star < 10; star++) {
          final x = (seed * 11 + star * 29) % 98.0;
          final y = (seed * 7 + star * 17) % 66.0;
          canvas.drawCircle(Offset(x, y), 0.8 + star % 3 * 0.25,
              Paint()..color = Colors.white.withValues(alpha: 0.8));
        }
        break;
    }
  }

  void _drawGradeScene(Canvas canvas, int seed) {
    final parchment = Paint()
      ..color = const Color(0xFFE5C98E).withValues(alpha: 0.78);
    final ink = Paint()
      ..color = const Color(0xFF38271F).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    final brass = Paint()
      ..color = const Color(0xFFE8BD69).withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    switch (astrologer.grade) {
      case 'A1':
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(4, 75, 30, 12), const Radius.circular(3)),
            parchment);
        for (var line = 0; line < 3; line++) {
          canvas.drawLine(
              Offset(7, 78 + line * 3.0), Offset(31, 78 + line * 3.0), ink);
        }
        canvas.drawLine(const Offset(17, 76), const Offset(17, 87), ink);
        break;
      case 'A2':
        canvas.drawOval(const Rect.fromLTWH(79, 34, 18, 25), brass);
        canvas.drawOval(const Rect.fromLTWH(83, 38, 10, 17), brass);
        canvas.drawLine(const Offset(88, 32), const Offset(88, 62), brass);
        canvas.drawLine(const Offset(77, 47), const Offset(99, 47), brass);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(2, 72, 20, 7), const Radius.circular(1)),
            parchment);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(4, 68, 20, 7), const Radius.circular(1)),
            parchment);
        break;
      case 'A3':
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                const Rect.fromLTWH(3, 72, 27, 11), const Radius.circular(2)),
            parchment);
        canvas.drawArc(const Rect.fromLTWH(7, 75, 19, 5), 0.1, 2.8, false, ink);
        canvas.drawLine(const Offset(78, 27), const Offset(97, 20), brass);
        canvas.drawCircle(const Offset(96, 20), 3, brass);
        canvas.drawLine(const Offset(83, 25), const Offset(88, 39), brass);
        for (var rail = 0; rail < 3; rail++) {
          canvas.drawLine(
              Offset(2, 84 + rail * 4.0), Offset(29, 84 + rail * 4.0), brass);
        }
        break;
      case 'A4':
        for (var flask = 0; flask < 2; flask++) {
          final x = flask == 0 ? 7.0 : 84.0;
          canvas.drawLine(Offset(x + 4, 42), Offset(x + 4, 49), brass);
          canvas.drawLine(Offset(x + 10, 42), Offset(x + 10, 49), brass);
          canvas.drawOval(Rect.fromLTWH(x, 47, 14, 17), brass);
          canvas.drawArc(Rect.fromLTWH(x + 2, 52, 10, 9), 0.1, 2.9, false, ink);
        }
        canvas.drawCircle(const Offset(13, 71), 7, brass);
        canvas.drawArc(
            const Rect.fromLTWH(7, 62, 20, 18), 3.2, 2.6, false, brass);
        break;
      case 'A5':
        final vellum = Path()
          ..moveTo(3, 78)
          ..lineTo(34, 72)
          ..lineTo(33, 91)
          ..lineTo(4, 94)
          ..close();
        canvas.drawPath(vellum, parchment);
        for (var line = 0; line < 3; line++) {
          canvas.drawLine(
              Offset(7, 81 + line * 4.0), Offset(30, 78 + line * 4.0), ink);
        }
        canvas.drawLine(const Offset(79, 19), const Offset(94, 58), brass);
        canvas.drawOval(const Rect.fromLTWH(91, 55, 4, 9), brass);
        break;
      case 'A6':
        canvas.drawCircle(const Offset(88, 48), 16, brass);
        canvas.drawCircle(const Offset(88, 48), 11, brass);
        canvas.drawCircle(const Offset(88, 48), 5, brass);
        for (var ray = 0; ray < 8; ray++) {
          final angle = ray * math.pi / 4;
          canvas.drawLine(
              Offset(88 + 6 * math.cos(angle), 48 + 6 * math.sin(angle)),
              Offset(88 + 19 * math.cos(angle), 48 + 19 * math.sin(angle)),
              brass);
        }
        canvas.drawLine(
            const Offset(0, 18),
            const Offset(77, 45),
            Paint()
              ..color = const Color(0xFFFFE8A4).withValues(alpha: 0.24)
              ..strokeWidth = 5);
        break;
    }
  }

  void _drawTurban(
      Canvas canvas, double faceLeft, double faceTop, double faceWidth) {
    final wrap = Path()
      ..moveTo(faceLeft - 4, faceTop + 17)
      ..quadraticBezierTo(faceLeft - 8, faceTop - 13, 50, faceTop - 14)
      ..quadraticBezierTo(faceLeft + faceWidth + 8, faceTop - 13,
          faceLeft + faceWidth + 4, faceTop + 17)
      ..quadraticBezierTo(50, faceTop + 5, faceLeft - 4, faceTop + 17)
      ..close();
    final color = astrologer.portraitSeed.isEven
        ? const Color(0xFF98633C)
        : const Color(0xFF5B527D);
    canvas.drawPath(wrap, Paint()..color = color);
    canvas.drawArc(
        Rect.fromLTWH(34, faceTop - 9, 32, 18),
        3.3,
        2.9,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4);
    canvas.drawCircle(
        Offset(50, faceTop + 1), 2.4, Paint()..color = const Color(0xFFE8BD69));
  }

  void _drawScarf(
      Canvas canvas, double faceLeft, double faceTop, double faceWidth) {
    final scarf = Paint()
      ..color = astrologer.portraitSeed.isEven
          ? const Color(0xFF9B5972)
          : const Color(0xFF4E7180);
    final veil = Path()
      ..moveTo(faceLeft - 7, faceTop + 17)
      ..quadraticBezierTo(faceLeft - 7, faceTop - 13, 50, faceTop - 14)
      ..quadraticBezierTo(faceLeft + faceWidth + 8, faceTop - 12,
          faceLeft + faceWidth + 7, faceTop + 24)
      ..lineTo(89, 79)
      ..quadraticBezierTo(72, 68, faceLeft + faceWidth - 2, faceTop + 16)
      ..quadraticBezierTo(50, faceTop + 4, faceLeft - 3, faceTop + 19)
      ..lineTo(13, 77)
      ..close();
    canvas.drawPath(veil, scarf);
    canvas.drawCircle(
        Offset(50, faceTop + 8), 2.4, Paint()..color = const Color(0xFFE8BD69));
  }

  void _drawFacialHair(Canvas canvas, Paint hair, double eyeY) {
    final moustache = Path()
      ..moveTo(40, eyeY + 12)
      ..quadraticBezierTo(46, eyeY + 8, 50, eyeY + 12)
      ..quadraticBezierTo(55, eyeY + 8, 60, eyeY + 12)
      ..quadraticBezierTo(56, eyeY + 18, 50, eyeY + 15)
      ..quadraticBezierTo(45, eyeY + 18, 40, eyeY + 12)
      ..close();
    canvas.drawPath(moustache, hair);
    if (astrologer.age < 62) return;
    final beard = Path()
      ..moveTo(42, eyeY + 17)
      ..quadraticBezierTo(50, eyeY + 22, 58, eyeY + 17)
      ..lineTo(55, 86)
      ..quadraticBezierTo(50, 92, 45, 86)
      ..close();
    canvas.drawPath(beard, hair);
    final highlights = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..strokeWidth = 0.7;
    for (var strand = 0; strand < 5; strand++) {
      canvas.drawLine(Offset(46 + strand * 2.0, eyeY + 21),
          Offset(46 + strand * 1.7, 85 + strand % 3), highlights);
    }
  }

  void _drawGlasses(Canvas canvas, double eyeY, double eyeOffset) {
    final glasses = Paint()
      ..color = const Color(0xFF342B2A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawOval(
        Rect.fromLTWH(50 - eyeOffset - 8, eyeY - 4, 13, 10), glasses);
    canvas.drawOval(
        Rect.fromLTWH(50 + eyeOffset - 5, eyeY - 4, 13, 10), glasses);
    canvas.drawLine(Offset(49, eyeY), Offset(51, eyeY), glasses);
  }

  @override
  bool shouldRepaint(covariant _PortraitPainter oldDelegate) =>
      oldDelegate.astrologer.id != astrologer.id;
}
