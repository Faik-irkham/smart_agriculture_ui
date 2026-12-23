import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

class LandscapePalette {
  const LandscapePalette({
    required this.sky,
    required this.sunCore,
    required this.sunGlow,
    required this.mountainFar,
    required this.mountainNear,
    required this.terraceFar,
    required this.terraceNear,
    required this.shine,
    required this.silhouette,
  });

  final List<Color> sky;
  final Color sunCore;
  final Color sunGlow;
  final Color mountainFar;
  final Color mountainNear;
  final Color terraceFar;
  final Color terraceNear;
  final Color shine;
  final Color silhouette;

  /// Fajar di sawah: langit teal ke jingga.
  static const dawn = LandscapePalette(
    sky: [Color(0xFF26444F), Color(0xFFB9795A), Color(0xFFF2C58C)],
    sunCore: Color(0xFFFFE6AE),
    sunGlow: Color(0xFFFFB86B),
    mountainFar: Color(0xFF7C7F86),
    mountainNear: Color(0xFF4F6457),
    terraceFar: Color(0xFF7D9A45),
    terraceNear: Color(0xFF14301E),
    shine: Color(0xFFFFD9A0),
    silhouette: Color(0xFF0E2118),
  );

  /// Siang yang cerah.
  static const day = LandscapePalette(
    sky: [Color(0xFF5FA6BE), Color(0xFFA9D3CF), Color(0xFFE6EFCF)],
    sunCore: Color(0xFFFFF6D3),
    sunGlow: Color(0xFFFFF0B0),
    mountainFar: Color(0xFF86A6AA),
    mountainNear: Color(0xFF5E8A6B),
    terraceFar: Color(0xFF9BC55A),
    terraceNear: Color(0xFF234A2C),
    shine: Color(0xFFE9F6FF),
    silhouette: Color(0xFF14301F),
  );
}

/// Sawah terasering dengan gunung api di belakang, digambar penuh dengan kode.
/// Kalau [showDrone] aktif, drone memindai lahan; posisinya ikut [progress].
class LandscapePainter extends CustomPainter {
  LandscapePainter({
    this.palette = LandscapePalette.dawn,
    this.showDrone = false,
    Animation<double>? progress,
    this.sunX = 0.70,
    this.horizon = 0.50,
  }) : _progress = progress,
       super(repaint: progress);

  final LandscapePalette palette;
  final bool showDrone;
  final Animation<double>? _progress;
  final double sunX;

  /// Posisi kaki gunung, sebagai pecahan tinggi kanvas.
  final double horizon;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final s = w / 390;
    final t = _progress?.value ?? 0;
    canvas.clipRect(Offset.zero & size);

    // Langit
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: palette.sky,
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromLTWH(0, 0, w, h * horizon)),
    );

    // Matahari
    final sun = Offset(w * sunX, h * (horizon - 0.17));
    canvas.drawCircle(
      sun,
      w * 0.5,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.sunGlow.withValues(alpha: 0.55),
            palette.sunGlow.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: sun, radius: w * 0.5)),
    );
    canvas.drawCircle(sun, 30 * s, Paint()..color = palette.sunCore);

    // Gunung api jauh
    final far = Path()..moveTo(0, h * (horizon + 0.02));
    far.lineTo(w * 0.16, h * (horizon - 0.02));
    far.quadraticBezierTo(w * 0.30, h * (horizon - 0.08), w * 0.40, h * (horizon - 0.19));
    far.lineTo(w * 0.47, h * (horizon - 0.205));
    far.quadraticBezierTo(w * 0.52, h * (horizon - 0.19), w * 0.58, h * (horizon - 0.12));
    far.quadraticBezierTo(w * 0.72, h * (horizon - 0.02), w, h * horizon);
    far.lineTo(w, h * (horizon + 0.12));
    far.lineTo(0, h * (horizon + 0.12));
    far.close();
    canvas.drawPath(far, Paint()..color = palette.mountainFar.withValues(alpha: 0.85));

    // Asap tipis dari kawah
    for (var i = 0; i < 4; i++) {
      final dx = sin(t * 2 * pi + i) * 3 * s;
      canvas.drawCircle(
        Offset(w * 0.44 + dx + i * 7 * s, h * (horizon - 0.215) - i * 7 * s),
        (3 + i * 2.2) * s,
        Paint()..color = Colors.white.withValues(alpha: 0.10 - i * 0.02),
      );
    }

    // Bukit dekat
    final near = Path()..moveTo(0, h * (horizon + 0.03));
    for (double x = 0; x <= w; x += 6) {
      final y = h * (horizon + 0.035) -
          sin(x / w * pi * 1.6 + 0.6) * 18 * s -
          sin(x / w * pi * 4.2) * 5 * s;
      near.lineTo(x, y);
    }
    near
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(near, Paint()..color = palette.mountainNear);

    // Terasering sawah
    const bands = 7;
    for (var i = 0; i < bands; i++) {
      final k = i / (bands - 1);
      final baseY = h * horizon + h * (1 - horizon) * (0.12 + 0.80 * pow(k, 1.2));
      final amp = (6 + i * 4) * s;
      final top = <Offset>[];
      for (double x = -10; x <= w + 10; x += 6) {
        final y = baseY +
            amp * sin(x / w * pi * (1.4 - k * 0.5) + i * 0.9) +
            amp * 0.35 * sin(x / w * pi * 5 + i * 2.1);
        top.add(Offset(x, y));
      }
      final band = Path()..moveTo(top.first.dx, top.first.dy);
      for (final p in top.skip(1)) {
        band.lineTo(p.dx, p.dy);
      }
      band
        ..lineTo(w + 10, h)
        ..lineTo(-10, h)
        ..close();
      final color = Color.lerp(palette.terraceFar, palette.terraceNear, k)!;
      canvas.drawPath(band, Paint()..color = color);

      // Air yang memantulkan langit di tepi petak
      final edge = Path()..moveTo(top.first.dx, top.first.dy);
      for (final p in top.skip(1)) {
        edge.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.2 + k * 1.5) * s
          ..color = palette.shine.withValues(alpha: 0.45 - k * 0.3),
      );
    }

    // Pohon kelapa
    _palm(canvas, Offset(w * 0.10, h * (horizon + 0.20)), 70 * s, -0.08);
    _palm(canvas, Offset(w * 0.17, h * (horizon + 0.23)), 52 * s, 0.10);
    _palm(canvas, Offset(w * 0.90, h * (horizon + 0.16)), 62 * s, 0.12);

    if (showDrone) _drone(canvas, size, s, t);
  }

  void _palm(Canvas canvas, Offset base, double height, double lean) {
    final paint = Paint()
      ..color = palette.silhouette
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final top = base + Offset(height * lean * 2.4, -height);
    final trunk = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx + height * lean * 0.4,
        base.dy - height * 0.6,
        top.dx,
        top.dy,
      );
    canvas.drawPath(trunk, paint..strokeWidth = height * 0.05);

    paint.strokeWidth = height * 0.045;
    const fronds = [-2.7, -2.2, -1.6, -1.0, -0.45, 0.1];
    for (final a in fronds) {
      final len = height * 0.42;
      final end = top + Offset(cos(a) * len, sin(a) * len * 0.6 + len * 0.35);
      final ctrl = top + Offset(cos(a) * len * 0.6, sin(a) * len * 0.6 - len * 0.1);
      canvas.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy),
        paint,
      );
    }
  }

  void _drone(Canvas canvas, Size size, double s, double t) {
    final w = size.width;
    final h = size.height;
    final a = t * 2 * pi;
    final p = Offset(w * (0.5 + 0.26 * sin(a)), h * (0.20 + 0.035 * sin(a * 2)));
    final groundY = h * (horizon + 0.25);
    final spread = w * 0.17;

    // Kerucut pindai
    final cone = Path()
      ..moveTo(p.dx, p.dy + 6 * s)
      ..lineTo(p.dx + spread, groundY)
      ..lineTo(p.dx - spread, groundY)
      ..close();
    canvas.drawPath(
      cone,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.lime.withValues(alpha: 0.45),
            AppColors.lime.withValues(alpha: 0.05),
          ],
        ).createShader(Rect.fromLTRB(p.dx - spread, p.dy, p.dx + spread, groundY)),
    );

    // Elips pindai di tanah dan garis yang menyapu
    final oval = Rect.fromCenter(
      center: Offset(p.dx, groundY),
      width: spread * 2,
      height: 26 * s,
    );
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4 * s
      ..color = AppColors.lime.withValues(alpha: 0.85);
    canvas.drawOval(oval, ring);
    canvas.drawOval(oval.deflate(oval.width * 0.18), ring..color = AppColors.lime.withValues(alpha: 0.4));
    final sweep = (sin(a * 3) + 1) / 2;
    final sx = oval.left + oval.width * sweep;
    final dy = oval.height / 2 * sqrt(max(0, 1 - pow((sx - oval.center.dx) / (oval.width / 2), 2)));
    canvas.drawLine(
      Offset(sx, groundY - dy),
      Offset(sx, groundY + dy),
      Paint()
        ..strokeWidth = 2 * s
        ..color = AppColors.lime,
    );

    // Badan drone
    final body = Paint()..color = const Color(0xFF1C2420);
    final arm = Paint()
      ..color = const Color(0xFF1C2420)
      ..strokeWidth = 2.2 * s
      ..strokeCap = StrokeCap.round;
    for (final d in [const Offset(-1, -1), const Offset(1, -1), const Offset(-1, 1), const Offset(1, 1)]) {
      final tip = p + Offset(d.dx * 15 * s, d.dy * 5 * s);
      canvas.drawLine(p, tip, arm);
      canvas.drawOval(
        Rect.fromCenter(center: tip + Offset(0, -2.5 * s), width: 16 * s, height: 2.6 * s),
        Paint()..color = Colors.black.withValues(alpha: 0.5),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: p, width: 16 * s, height: 8 * s),
        Radius.circular(3 * s),
      ),
      body,
    );
    canvas.drawCircle(p + Offset(0, 3 * s), 1.6 * s, Paint()..color = AppColors.lime);
  }

  @override
  bool shouldRepaint(LandscapePainter old) =>
      old.palette != palette || old.showDrone != showDrone || old.sunX != sunX;
}
