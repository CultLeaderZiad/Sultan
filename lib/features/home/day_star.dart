import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/khatam.dart';
import '../../core/money.dart';

/// Today's allowance as a tiled star whose band drains as money is spent.
class DayStar extends StatelessWidget {
  const DayStar({
    super.key,
    required this.amount,
    required this.format,
    required this.left,
    required this.over,
    this.maxSize = 256,
  });

  final Money amount;
  final Format format;

  /// The share of today's allowance still unspent, from 0 to 1.
  final double left;

  /// Past the limit: the whole band turns to the warning colour.
  final bool over;

  final double maxSize;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = math.min(box.maxWidth, maxSize);
      return Semantics(
        label: format.money(amount),
        excludeSemantics: true,
        child: TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: over ? 1 : left.clamp(0.0, 1.0)),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (context, level, child) => CustomPaint(
            size: Size.square(size),
            painter: StarBandPainter(
              level,
              over ? Glaze.panelBole : Glaze.panelTurquoise,
              context.glaze.panel,
            ),
            child: child,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: SizedBox(
                width: size * .48,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        format.number(amount),
                        style: context.text.displayLarge!.copyWith(
                          fontSize: 60,
                          height: 1.1,
                          color: Glaze.onPanel,
                        ),
                      ),
                      Text(
                        format.symbol,
                        style: context.text.titleLarge!.copyWith(
                          color: Glaze.onPanelMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A star-shaped band filled from the bottom up to [level].
class StarBandPainter extends CustomPainter {
  const StarBandPainter(this.level, this.fill, this.center);

  final double level;
  final Color fill;
  final Color center;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final band = khatamPath(c, r * .9);
    final top = c.dy - r * .9;
    canvas
      ..drawPath(
        khatamPath(c, r - 1),
        Paint()
          ..color = Colors.white.withValues(alpha: .5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..drawPath(band, Paint()..color = Colors.white.withValues(alpha: .16))
      ..save()
      ..clipRect(
        Rect.fromLTRB(0, top + r * 1.8 * (1 - level), size.width, size.height),
      )
      ..drawPath(band, Paint()..color = fill)
      ..restore()
      ..drawPath(khatamPath(c, r * .74), Paint()..color = center);
  }

  @override
  bool shouldRepaint(StarBandPainter old) =>
      old.level != level || old.fill != fill || old.center != center;
}
