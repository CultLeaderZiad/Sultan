import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// The khatam: the eight-pointed star made of two overlapping squares.
Path khatamPath(Offset center, double radius) {
  // Where the two squares cross, relative to the outer points.
  const inner = 0.7654;
  final path = Path();
  for (var i = 0; i < 16; i++) {
    final r = i.isEven ? radius : radius * inner;
    final angle = i * math.pi / 8 - math.pi / 2;
    final p = center + Offset(math.cos(angle), math.sin(angle)) * r;
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// A lattice of khatams joined by crosses, as laid on tiled walls.
class KhatamLattice extends CustomPainter {
  const KhatamLattice({required this.color, this.cell = 56});

  final Color color;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    // Neighbouring stars meet point to point; the gaps form the crosses.
    for (var y = 0.0; y <= size.height + cell; y += cell) {
      for (var x = 0.0; x <= size.width + cell; x += cell) {
        canvas
          ..drawPath(khatamPath(Offset(x, y), cell / 2), line)
          ..drawPath(khatamPath(Offset(x, y), cell / 4), line);
      }
    }
  }

  @override
  bool shouldRepaint(KhatamLattice old) =>
      old.color != color || old.cell != cell;
}

class KhatamStar extends StatelessWidget {
  const KhatamStar({
    super.key,
    required this.size,
    required this.color,
    this.filled = true,
    this.ring,
  });

  final double size;
  final Color color;
  final bool filled;

  /// Drawn around the star to mark the current one.
  final Color? ring;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _StarPainter(color, filled, ring),
  );
}

/// A star that fills from the bottom as a goal gets closer.
class KhatamProgress extends StatelessWidget {
  const KhatamProgress(this.value, {super.key, this.size = 72});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final g = context.glaze;
    final target = value.clamp(0.0, 1.0);
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: target),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, filled, _) => CustomPaint(
        size: Size.square(size),
        painter: _FillPainter(filled, g.turquoise, g.ground, g.line),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Text(
              '${(target * 100).floor()}%',
              textScaler: TextScaler.noScaling,
              style: context.text.titleSmall!.copyWith(
                fontSize: size * .2,
                // The label sits on the fill once it passes the middle.
                color: target > .6 ? Glaze.light.surface : g.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FillPainter extends CustomPainter {
  const _FillPainter(this.value, this.fill, this.empty, this.line);
  final double value;
  final Color fill;
  final Color empty;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final star = khatamPath(size.center(Offset.zero), size.width / 2 - 1);
    canvas
      ..drawPath(star, Paint()..color = empty)
      ..save()
      ..clipRect(
        Rect.fromLTRB(0, size.height * (1 - value), size.width, size.height),
      )
      ..drawPath(star, Paint()..color = fill)
      ..restore()
      ..drawPath(
        star,
        Paint()
          ..color = value == 0 ? line : fill
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
  }

  @override
  bool shouldRepaint(_FillPainter old) =>
      old.value != value || old.fill != fill || old.empty != empty;
}

/// Stars within stars, the centrepiece of a tiled wall.
class KhatamRosette extends CustomPainter {
  const KhatamRosette();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final white = Colors.white.withValues(alpha: .5);
    canvas
      ..drawPath(khatamPath(c, r), line(white, 1.2))
      ..drawPath(khatamPath(c, r * .88), Paint()..color = Glaze.panelTurquoise)
      ..drawPath(khatamPath(c, r * .64), Paint()..color = Glaze.light.panel);
    // Eight small stars set in the dark band.
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + math.pi / 8;
      canvas.drawPath(
        khatamPath(c + Offset(math.cos(a), math.sin(a)) * r * .41, r * .085),
        Paint()..color = Colors.white,
      );
    }
    canvas
      ..drawPath(khatamPath(c, r * .29), Paint()..color = Glaze.panelBole)
      ..drawPath(khatamPath(c, r * .15), Paint()..color = Glaze.light.panel);
  }

  @override
  bool shouldRepaint(KhatamRosette old) => false;
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.color, this.filled, this.ring);
  final Color color;
  final bool filled;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    if (ring != null) {
      canvas.drawPath(
        khatamPath(center, r),
        stroke
          ..color = ring!
          ..strokeWidth = 1.8,
      );
    }
    final starRadius = ring == null ? r * .86 : r * .6;
    canvas.drawPath(
      khatamPath(center, starRadius),
      filled ? (Paint()..color = color) : (stroke..color = color),
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.color != color || old.filled != filled || old.ring != ring;
}
