import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'widgets.dart';

// ======================= PETA (ILUSTRASI) =======================

class MapPainter extends CustomPainter {
  final Pal p;
  MapPainter(this.p);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = p.surfaceAlt);
    // taman
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(-20, h * 0.66, w * 0.46, h * 0.5), const Radius.circular(48)),
        Paint()..color = p.sage.withAlpha(95));
    // air
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.60, -20, w * 0.55, h * 0.26), const Radius.circular(56)),
        Paint()..color = const Color(0xFF8FBFD3).withAlpha(85));
    final road = Paint()
      ..color = p.surface
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.10, -10), Offset(w * 0.22, h + 10), road);
    canvas.drawLine(Offset(-10, h * 0.36), Offset(w + 10, h * 0.20), road);
    canvas.drawLine(Offset(-10, h * 0.74), Offset(w + 10, h * 0.62), road);
    canvas.drawLine(Offset(w * 0.68, -10), Offset(w * 0.56, h + 10), road);
    final thin = Paint()
      ..color = p.surface
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.40, h * 0.28), Offset(w * 0.46, h * 0.70), thin);
    canvas.drawLine(Offset(w * 0.82, h * 0.18), Offset(w * 0.90, h * 0.9), thin);
  }

  @override
  bool shouldRepaint(covariant MapPainter old) => old.p != p;
}

class _PinPainter extends CustomPainter {
  final Color fill, outline, ring;
  final bool selected;
  _PinPainter(this.fill, this.outline, this.ring, this.selected);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(20, 47)
      ..cubicTo(20, 47, 3, 31, 3, 19)
      ..arcToPoint(const Offset(37, 19),
          radius: const Radius.circular(17), clockwise: true)
      ..cubicTo(37, 31, 20, 47, 20, 47)
      ..close();
    if (selected) {
      canvas.drawCircle(
          const Offset(20, 19),
          23,
          Paint()
            ..color = ring
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4);
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round);
    canvas.drawPath(path, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(covariant _PinPainter o) =>
      o.fill != fill || o.selected != selected;
}

class MapPin extends StatelessWidget {
  final IconData icon;
  final bool selected;
  const MapPin({super.key, required this.icon, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final pin = SizedBox(
      width: 40,
      height: 48,
      child: Stack(children: [
        CustomPaint(
            size: const Size(40, 48),
            painter: _PinPainter(c.primary, c.surface, c.accent, selected)),
        Positioned(
            left: 11, top: 10, child: Icon(icon, size: 18, color: c.onPrimary)),
      ]),
    );
    return selected
        ? Transform.scale(
            scale: 1.25, alignment: Alignment.bottomCenter, child: pin)
        : pin;
  }
}

class MapIllustration extends StatelessWidget {
  final List<(IconData, double, double)> pins;
  final Widget? overlay;
  const MapIllustration({super.key, required this.pins, this.overlay});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: LayoutBuilder(builder: (ctx, box) {
          return Stack(children: [
            Positioned.fill(child: CustomPaint(painter: MapPainter(c))),
            for (final p in pins)
              Positioned(
                  left: p.$2 * box.maxWidth - 20,
                  top: p.$3 * box.maxHeight - 48,
                  child: MapPin(icon: p.$1)),
            if (overlay != null) Positioned(left: 16, bottom: 16, child: overlay!),
          ]);
        }),
      ),
    );
  }
}

class SkylinePainter extends CustomPainter {
  final Pal p;
  SkylinePainter(this.p);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = p.primaryTint);
    canvas.drawCircle(Offset(w * 0.8, h * 0.28), 26, Paint()..color = p.accent.withAlpha(150));
    final heights = [0.42, 0.62, 0.36, 0.74, 0.5, 0.58];
    final bw = w / heights.length;
    final fill = Paint()..color = p.sage.withAlpha(170);
    final win = Paint()..color = p.surface.withAlpha(170);
    for (var i = 0; i < heights.length; i++) {
      final bh = h * heights[i];
      final r = Rect.fromLTWH(i * bw + 8, h - bh, bw - 16, bh);
      canvas.drawRRect(
          RRect.fromRectAndCorners(r,
              topLeft: const Radius.circular(8), topRight: const Radius.circular(8)),
          fill);
      for (var y = r.top + 14; y < h - 16; y += 22) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(r.left + 10, y, r.width - 20, 8), const Radius.circular(3)),
            win);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SkylinePainter old) => old.p != p;
}

