import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

/// Grafik garis kelembapan 24 jam dengan garis ambang putus-putus.
class MoistureChartPainter extends CustomPainter {
  MoistureChartPainter({
    required this.values,
    required this.threshold,
    this.minV = 15,
    this.maxV = 60,
  });

  final List<double> values;
  final double threshold;
  final double minV;
  final double maxV;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    double y(double v) => h - (v - minV) / (maxV - minV) * h;
    double x(int i) => i / (values.length - 1) * w;

    final pts = [for (var i = 0; i < values.length; i++) Offset(x(i), y(values[i]))];
    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final p0 = pts[i - 1];
      final p1 = pts[i];
      final mx = (p0.dx + p1.dx) / 2;
      line.cubicTo(mx, p0.dy, mx, p1.dy, p1.dx, p1.dy);
    }

    final area = Path.from(line)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.water.withValues(alpha: 0.35),
            AppColors.water.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = AppColors.water,
    );

    // Ambang
    final ty = y(threshold);
    final dash = Paint()
      ..strokeWidth = 1.2
      ..color = AppColors.sun.withValues(alpha: 0.9);
    for (double dx = 0; dx < w; dx += 8) {
      canvas.drawLine(Offset(dx, ty), Offset(min(dx + 4, w), ty), dash);
    }
    final tp = TextPainter(
      text: TextSpan(
        text: 'ambang ${threshold.round()}%',
        style: const TextStyle(color: AppColors.sun, fontSize: 10, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(0, ty - tp.height - 3));

    final last = pts.last;
    canvas.drawCircle(last, 7, Paint()..color = AppColors.water.withValues(alpha: 0.3));
    canvas.drawCircle(last, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(MoistureChartPainter old) =>
      old.values != values || old.threshold != threshold;
}

class GaugeSegment {
  const GaugeSegment(this.share, this.color);
  final double share;
  final Color color;
}

/// Setengah lingkaran yang dibagi per jenis tanaman.
class CropGaugePainter extends CustomPainter {
  CropGaugePainter({required this.segments, required this.progress})
    : super(repaint: progress);

  final List<GaugeSegment> segments;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const stroke = 16.0;
    final center = Offset(size.width / 2, size.height - 4);
    final radius = min(size.width / 2, size.height) - stroke / 2 - 16;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Garis skala
    const ticks = 48;
    for (var i = 0; i <= ticks; i++) {
      final a = pi + pi * i / ticks;
      final major = i % 6 == 0;
      final r1 = radius + stroke / 2 + 5;
      final r2 = r1 + (major ? 8 : 4);
      canvas.drawLine(
        center + Offset(cos(a) * r1, sin(a) * r1),
        center + Offset(cos(a) * r2, sin(a) * r2),
        Paint()
          ..strokeWidth = major ? 1.6 : 1
          ..color = Colors.white.withValues(alpha: major ? 0.4 : 0.18),
      );
    }

    canvas.drawArc(
      rect,
      pi,
      pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.07),
    );

    final gap = stroke / radius + 0.05;
    final p = Curves.easeOutCubic.transform(progress.value);
    var start = pi;
    for (final s in segments) {
      final full = s.share * pi;
      final sweep = max(0.0, full * p - gap);
      if (sweep > 0) {
        canvas.drawArc(
          rect,
          start + gap / 2,
          sweep,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..strokeCap = StrokeCap.round
            ..color = s.color,
        );
      }
      start += full * p;
    }
  }

  @override
  bool shouldRepaint(CropGaugePainter old) => old.segments != segments;
}
