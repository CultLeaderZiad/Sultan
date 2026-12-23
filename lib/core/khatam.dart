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
        painter: _FillPainter(filled, g.turquoiseInk, g.ground, g.line),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Text(
              '${(target * 100).floor()}%',
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.3),
              style: context.text.titleSmall!.copyWith(
                fontSize: size * .2,
                // The label sits on the fill once it passes the middle.
                color: target > .6 ? g.surface : g.ink,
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

/// Numbered stars around a circle: one per turn or month, filled when done.
/// Runs in reading direction from the top.
class KhatamRing extends StatelessWidget {
  const KhatamRing({
    super.key,
    required this.count,
    required this.done,
    required this.marked,
    required this.center,
  });

  final int count;
  final int done;

  /// The star to point out, counted from 1.
  final int marked;
  final Widget center;

  static const _maxSize = 280.0;

  @override
  Widget build(BuildContext context) {
    final g = context.glaze;
    final turn = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return LayoutBuilder(
      builder: (context, box) {
        final size = math.min(box.maxWidth, _maxSize);
        final radius = size / 2 - 24;
        final star = math.min(44.0, 2 * math.pi * radius / count);
        return Center(
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (var i = 1; i <= count; i++)
                  Transform.translate(
                    offset: Offset.fromDirection(
                      turn * (i - 1) * 2 * math.pi / count - math.pi / 2,
                      radius,
                    ),
                    child: ExcludeSemantics(child: _star(context, g, i, star)),
                  ),
                SizedBox(
                  width: size * .54,
                  child: FittedBox(fit: BoxFit.scaleDown, child: center),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _star(BuildContext context, Glaze g, int i, double size) {
    final filled = i <= done;
    final isMarked = i == marked;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          KhatamStar(
            size: size,
            color: isMarked
                ? g.cobalt
                : filled
                ? g.turquoiseInk
                : g.muted.withValues(alpha: .5),
            filled: filled || isMarked,
            ring: isMarked ? g.cobalt : null,
          ),
          // Smaller than this the numbers cannot be read.
          if (size >= 26)
            SizedBox(
              width: size * (isMarked ? .36 : .46),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$i',
                  style: context.text.labelMedium!.copyWith(
                    color: filled || isMarked ? g.surface : g.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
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
