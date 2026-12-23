import 'dart:math';

import 'package:flutter/material.dart';

import '../data/mock.dart';
import '../theme.dart';

/// Peta udara petak-petak sawah. Mode NDVI mewarnai tiap petak
/// sesuai indeks kesehatan tanamannya.
class FieldMapPainter extends CustomPainter {
  FieldMapPainter({
    required this.plots,
    required this.selectedId,
    required this.ndvi,
    required this.pulse,
    this.topInset = 0,
  }) : super(repaint: pulse);

  final List<Plot> plots;
  final String selectedId;
  final bool ndvi;
  final Animation<double> pulse;

  /// Ruang kosong di atas peta (untuk judul), petak digambar di bawahnya.
  final double topInset;

  static Path plotPath(Plot p, Size s, [double topInset = 0]) {
    final h = s.height - topInset;
    final pts = p.shape.map((o) => Offset(o.dx * s.width, topInset + o.dy * h)).toList();
    return Path()..addPolygon(pts, true);
  }

  static Color ndviColor(double v) {
    if (v < 0.5) {
      return Color.lerp(const Color(0xFFD64A2C), const Color(0xFFF0C24B), v / 0.5)!;
    }
    return Color.lerp(const Color(0xFFF0C24B), const Color(0xFF4FBF45), (v - 0.5) / 0.5)!;
  }

  static Color _aerialColor(Crop c) => switch (c) {
    Crop.padi => const Color(0xFF4E8F35),
    Crop.jagung => const Color(0xFF93A43A),
    Crop.cabai => const Color(0xFF3C6E2D),
  };

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final rect = Offset.zero & size;

    // Tanah dan pematang
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7D6C45), Color(0xFF5B5133)],
        ).createShader(rect),
    );

    final h = size.height - topInset;
    canvas.save();
    canvas.translate(0, topInset);

    // Saluran irigasi di antara baris B dan C
    final canal = Path()
      ..moveTo(0, h * 0.69)
      ..quadraticBezierTo(w * 0.30, h * 0.665, w * 0.50, h * 0.645)
      ..quadraticBezierTo(w * 0.70, h * 0.62, w, h * 0.575);
    canvas.drawPath(
      canal,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = const Color(0xFF3F7F98),
    );
    canvas.drawPath(
      canal,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.water.withValues(alpha: 0.8),
    );

    // Jalan tani
    final road = Path()
      ..moveTo(w * 0.40, 0)
      ..lineTo(w * 0.43, h * 0.355)
      ..lineTo(w * 0.475, h * 0.645)
      ..lineTo(w * 0.51, h);
    canvas.drawPath(
      road,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFCBB68A),
    );

    canvas.restore();

    for (final p in plots) {
      _plot(canvas, size, p);
    }

    // Rumpun pohon di tepi
    final rnd = Random(4);
    final tree = Paint();
    for (var i = 0; i < 34; i++) {
      final x = rnd.nextDouble() * w;
      final y = topInset + rnd.nextDouble() * h * 0.06 + (i.isEven ? -h * 0.03 : h * 0.955);
      final r = 6 + rnd.nextDouble() * 9;
      tree.color = Color.lerp(const Color(0xFF1E3D1F), const Color(0xFF2F5A2A), rnd.nextDouble())!;
      canvas.drawCircle(Offset(x + 2, y + 3), r, Paint()..color = Colors.black.withValues(alpha: 0.25));
      canvas.drawCircle(Offset(x, y), r, tree);
    }
  }

  void _plot(Canvas canvas, Size size, Plot p) {
    final path = plotPath(p, size, topInset);
    final bounds = path.getBounds();
    final fill = ndvi ? ndviColor(p.health) : _aerialColor(p.crop);
    canvas.drawPath(path, Paint()..color = fill);

    // Alur tanam mengikuti sisi atas petak
    final a = p.shape[0];
    final b = p.shape[1];
    final angle = atan2((b.dy - a.dy) * (size.height - topInset), (b.dx - a.dx) * size.width);
    canvas.save();
    canvas.clipPath(path);
    canvas.translate(bounds.center.dx, bounds.center.dy);
    canvas.rotate(angle);
    final reach = bounds.longestSide;
    final spacing = p.crop == Crop.padi ? 4.0 : 6.0;
    final row = Paint()..strokeWidth = 1.4;
    var i = 0;
    for (double y = -reach; y < reach; y += spacing, i++) {
      row.color = i.isEven
          ? Colors.black.withValues(alpha: 0.13)
          : Colors.white.withValues(alpha: 0.06);
      canvas.drawLine(Offset(-reach, y), Offset(reach, y), row);
    }
    canvas.restore();

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: 0.25),
    );

    if (p.id == selectedId) {
      final v = pulse.value;
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 + 10 * v
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.lime.withValues(alpha: 0.45 * (1 - v)),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.lime,
      );
    }

    // Label petak
    final selected = p.id == selectedId;
    final tp = TextPainter(
      text: TextSpan(
        text: p.id,
        style: TextStyle(
          color: selected ? AppColors.night : Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final c = bounds.center;
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: tp.width + 14, height: tp.height + 6),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      pill,
      Paint()
        ..color = selected ? AppColors.lime : Colors.black.withValues(alpha: 0.38),
    );
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(FieldMapPainter old) =>
      old.selectedId != selectedId || old.ndvi != ndvi || old.plots != plots || old.topInset != topInset;
}
