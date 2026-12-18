import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Escena del Inicio: cielo, rayos, montañas, cruz, Biblia abierta y paloma.
/// Se dibuja en código para no depender de imágenes externas ni de red.
class HeroScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // Cielo
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF123E7A), Color(0xFF2E72B8), Color(0xFF8FC0D8), Color(0xFFF3D69B)],
        stops: [0.0, 0.45, 0.78, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, sky);

    // Sol y rayos
    final sun = Offset(w * 0.72, h * 0.30);
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFF6D0), Color(0x77FFE9A8), Color(0x00FFE9A8)],
        stops: [0.0, 0.25, 1.0],
      ).createShader(Rect.fromCircle(center: sun, radius: h * 0.60));
    canvas.drawCircle(sun, h * 0.60, glow);

    final rays = Paint()
      ..color = const Color(0x33FFF0B8)
      ..strokeWidth = 2;
    for (int i = 0; i < 16; i++) {
      final a = i * math.pi / 8 + 0.12;
      final inner = h * 0.10;
      final outer = h * (i.isEven ? 0.58 : 0.46);
      canvas.drawLine(
        sun + Offset(math.cos(a) * inner, math.sin(a) * inner),
        sun + Offset(math.cos(a) * outer, math.sin(a) * outer),
        rays,
      );
    }

    // Montañas lejanas
    final far = Path()
      ..moveTo(0, h * 0.66)
      ..lineTo(w * 0.16, h * 0.48)
      ..lineTo(w * 0.30, h * 0.60)
      ..lineTo(w * 0.47, h * 0.41)
      ..lineTo(w * 0.63, h * 0.59)
      ..lineTo(w * 0.80, h * 0.46)
      ..lineTo(w, h * 0.62)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(far, Paint()..color = const Color(0xFF7C9DB6));

    // Montañas cercanas
    final near = Path()
      ..moveTo(0, h * 0.76)
      ..lineTo(w * 0.20, h * 0.60)
      ..lineTo(w * 0.38, h * 0.74)
      ..lineTo(w * 0.58, h * 0.56)
      ..lineTo(w * 0.78, h * 0.73)
      ..lineTo(w, h * 0.64)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(near, Paint()..color = const Color(0xFF3E6288));

    // Colina y cruz
    final hill = Path()
      ..moveTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.50, h * 0.72, w, h * 0.88)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF24466B));

    final crossX = w * 0.22;
    final crossY = h * 0.72;
    final crossPaint = Paint()..color = const Color(0xFFD9B25E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(crossX - 2, crossY, 4, h * 0.14),
        const Radius.circular(1),
      ),
      crossPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(crossX - h * 0.05, crossY + h * 0.035, h * 0.10, 4),
        const Radius.circular(1),
      ),
      crossPaint,
    );

    // Biblia abierta
    final cx = w * 0.50;
    final cy = h * 0.90;
    final half = w * 0.20;
    final page = Paint()..color = const Color(0xFFF6EBCF);
    final edge = Paint()
      ..color = const Color(0xFFC79A45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final leftPage = Path()
      ..moveTo(cx, cy - h * 0.055)
      ..quadraticBezierTo(cx - half * 0.55, cy - h * 0.075, cx - half, cy - h * 0.025)
      ..lineTo(cx - half, cy + h * 0.045)
      ..quadraticBezierTo(cx - half * 0.55, cy + h * 0.005, cx, cy + h * 0.03)
      ..close();
    final rightPage = Path()
      ..moveTo(cx, cy - h * 0.055)
      ..quadraticBezierTo(cx + half * 0.55, cy - h * 0.075, cx + half, cy - h * 0.025)
      ..lineTo(cx + half, cy + h * 0.045)
      ..quadraticBezierTo(cx + half * 0.55, cy + h * 0.005, cx, cy + h * 0.03)
      ..close();
    canvas.drawPath(leftPage, page);
    canvas.drawPath(rightPage, page);
    canvas.drawPath(leftPage, edge);
    canvas.drawPath(rightPage, edge);

    final lines = Paint()
      ..color = const Color(0x777A6430)
      ..strokeWidth = 1;
    for (int i = 0; i < 5; i++) {
      final y = cy - h * 0.035 + i * h * 0.014;
      canvas.drawLine(Offset(cx - half * 0.85, y), Offset(cx - half * 0.10, y + 1), lines);
      canvas.drawLine(Offset(cx + half * 0.10, y), Offset(cx + half * 0.85, y + 1), lines);
    }

    // Paloma
    final dove = Paint()..color = const Color(0xFFFDF8EA);
    final dx = w * 0.50;
    final dy = h * 0.58;
    final s = h * 0.055;
    final body = Path()
      ..moveTo(dx - s, dy)
      ..quadraticBezierTo(dx, dy - s * 0.8, dx + s * 1.1, dy - s * 0.15)
      ..quadraticBezierTo(dx + s * 1.5, dy - s * 0.5, dx + s * 1.8, dy - s * 0.2)
      ..quadraticBezierTo(dx + s * 1.1, dy + s * 0.25, dx + s * 0.4, dy + s * 0.35)
      ..quadraticBezierTo(dx - s * 0.3, dy + s * 0.55, dx - s, dy)
      ..close();
    canvas.drawPath(body, dove);
    final wing = Path()
      ..moveTo(dx - s * 0.2, dy - s * 0.1)
      ..quadraticBezierTo(dx - s * 0.1, dy - s * 1.1, dx + s * 0.7, dy - s * 0.8)
      ..quadraticBezierTo(dx + s * 0.1, dy - s * 0.35, dx - s * 0.2, dy - s * 0.1)
      ..close();
    canvas.drawPath(wing, Paint()..color = const Color(0xFFE8E2CF));
  }

  @override
  bool shouldRepaint(covariant HeroScenePainter oldDelegate) => false;
}

/// Fondo de pergamino real (grano, fibras y viñeta) para el lector.
class ParchmentPainter extends CustomPainter {
  final bool dark;
  const ParchmentPainter({this.dark = false});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final base = Paint()
      ..shader = (dark
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF18222F), Color(0xFF111A26), Color(0xFF1C2634)],
                )
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFBF5E6), Color(0xFFF3E8CE), Color(0xFFF8F1DF)],
                ))
          .createShader(rect);
    canvas.drawRect(rect, base);

    // Grano sutil y determinista
    final grain = Paint()..color = dark ? const Color(0x0AFFFFFF) : const Color(0x0A7A5A2A);
    final rnd = math.Random(1960);
    for (int i = 0; i < 380; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final r = 0.4 + rnd.nextDouble() * 1.4;
      canvas.drawCircle(Offset(x, y), r, grain);
    }

    // Fibras horizontales
    final fiber = Paint()
      ..color = dark ? const Color(0x08FFFFFF) : const Color(0x0D8A6A38)
      ..strokeWidth = 0.6;
    for (int i = 0; i < 14; i++) {
      final y = size.height * (i + 0.5) / 14;
      final off = math.sin(i * 2.7) * 12;
      canvas.drawLine(Offset(off, y), Offset(size.width - off, y + math.cos(i) * 2), fiber);
    }

    // Viñeta
    final vignette = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.1,
        colors: dark
            ? [const Color(0x00000000), const Color(0x00000000), const Color(0x33000000)]
            : [const Color(0x00000000), const Color(0x05000000), const Color(0x2A6A4A1E)],
        stops: const [0.55, 0.82, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, vignette);
  }

  @override
  bool shouldRepaint(covariant ParchmentPainter oldDelegate) => oldDelegate.dark != dark;
}
