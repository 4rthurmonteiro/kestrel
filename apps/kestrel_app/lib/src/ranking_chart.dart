import 'dart:math' as math;

import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

/// Chart colors, chosen per brightness. The series hue is slot 1 of the
/// reference palette, validated against each surface.
class ChartColors {
  const ChartColors._({
    required this.surface,
    required this.series,
    required this.grid,
    required this.textPrimary,
    required this.textSecondary,
  });

  factory ChartColors.of(Brightness brightness) => brightness == Brightness.dark
      ? const ChartColors._(
          surface: Color(0xFF191919),
          series: Color(0xFF338CED),
          grid: Color(0xFF303030),
          textPrimary: Color(0xFFEFEFEF),
          textSecondary: Color(0xFF9C9C9C),
        )
      : const ChartColors._(
          surface: Color(0xFFFFFFFF),
          series: Color(0xFF257DE0),
          grid: Color(0xFFE7E7E7),
          textPrimary: Color(0xFF191919),
          textSecondary: Color(0xFF666666),
        );

  /// The same colors on another surface, such as the app's own background.
  ChartColors onSurface(Color surface) => ChartColors._(
    surface: surface,
    series: series,
    grid: grid,
    textPrimary: textPrimary,
    textSecondary: textSecondary,
  );

  final Color surface;
  final Color series;
  final Color grid;
  final Color textPrimary;
  final Color textSecondary;
}

/// Ranking history as a line, position 1 at the top. Days the app was not
/// in the searched results break the line and show as hollow markers in a
/// band under the plot. Hover shows a crosshair and the day's value.
class RankingChart extends StatefulWidget {
  const RankingChart({super.key, required this.points});

  final List<RankingPoint> points;

  @override
  State<RankingChart> createState() => _RankingChartState();
}

class _RankingChartState extends State<RankingChart> {
  int? _hover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ChartColors.of(theme.brightness).onSurface(theme.colorScheme.surface);
    final style = theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, math.min(constraints.maxHeight, 360));
        final layout = _ChartLayout(widget.points, size);
        return MouseRegion(
          onHover: (e) => setState(() => _hover = layout.nearestIndex(e.localPosition.dx)),
          onExit: (_) => setState(() => _hover = null),
          child: GestureDetector(
            onTapDown: (d) => setState(() => _hover = layout.nearestIndex(d.localPosition.dx)),
            child: Semantics(
              label: _summary(widget.points),
              child: Align(
                alignment: Alignment.topLeft,
                child: CustomPaint(size: size, painter: _RankingPainter(layout, colors, style, _hover)),
              ),
            ),
          ),
        );
      },
    );
  }

  static String _summary(List<RankingPoint> points) {
    if (points.isEmpty) return 'No ranking history';
    final last = points.last;
    return 'Ranking history from ${points.first.day} to ${last.day}. '
        'Latest: ${last.position == null ? 'not ranked' : 'position ${last.position}'}.';
  }
}

class _ChartLayout {
  _ChartLayout(this.points, this.size) {
    final ranked = [for (final p in points) ?p.position];
    final worst = ranked.isEmpty ? 10 : ranked.reduce(math.max);
    step = _niceStep(worst);
    maxPosition = math.max(step * (worst / step).ceil(), 2);
    final days = [for (final p in points) DateTime.parse(p.day)];
    first = days.isEmpty ? DateTime(2000) : days.first;
    spanDays = days.isEmpty ? 0 : days.last.difference(first).inDays;
    hasUnranked = points.any((p) => p.position == null);
    plot = Rect.fromLTRB(36, 12, size.width - 44, size.height - 28 - (hasUnranked ? 40 : 0));
  }

  final List<RankingPoint> points;
  final Size size;
  late final int step;
  late final int maxPosition;
  late final DateTime first;
  late final int spanDays;
  late final bool hasUnranked;
  late final Rect plot;

  /// The "not ranked" band: a label, then hollow markers under it.
  double get unrankedLabelY => plot.bottom + 14;
  double get unrankedY => plot.bottom + 30;

  static int _niceStep(int worst) {
    for (final s in [1, 2, 5, 10, 20, 25, 50]) {
      if (worst / s <= 5) return s;
    }
    return 50;
  }

  List<int> get ticks => [
    1,
    for (var t = step; t <= maxPosition; t += step)
      if (t != 1) t,
  ];

  double xFor(int index) {
    if (spanDays == 0) return plot.center.dx;
    final d = DateTime.parse(points[index].day).difference(first).inDays;
    return plot.left + plot.width * d / spanDays;
  }

  double yFor(int position) => plot.top + plot.height * (position - 1) / (maxPosition - 1);

  Offset pointAt(int i) => Offset(xFor(i), points[i].position == null ? unrankedY : yFor(points[i].position!));

  int? nearestIndex(double x) {
    if (points.isEmpty) return null;
    var best = 0;
    for (var i = 1; i < points.length; i++) {
      if ((xFor(i) - x).abs() < (xFor(best) - x).abs()) best = i;
    }
    return best;
  }
}

class _RankingPainter extends CustomPainter {
  _RankingPainter(this.layout, this.colors, this.textStyle, this.hover);

  final _ChartLayout layout;
  final ChartColors colors;
  final TextStyle textStyle;
  final int? hover;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = layout.plot;
    final points = layout.points;
    final grid = Paint()
      ..color = colors.grid
      ..strokeWidth = 1;

    // Gridlines and y labels.
    for (final t in layout.ticks) {
      final y = layout.yFor(t);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _text(canvas, '$t', Offset(plot.left - 6, y), colors.textSecondary, align: _Align.right);
    }
    if (layout.hasUnranked) {
      final depth = points.firstWhere((p) => p.position == null).searchedDepth;
      _text(
        canvas,
        depth == null ? 'Not ranked' : 'Not in top $depth',
        Offset(plot.left, layout.unrankedLabelY),
        colors.textSecondary,
      );
    }
    if (points.isEmpty) return;

    // X labels: first and last day.
    _text(canvas, points.first.day, Offset(layout.xFor(0), size.height - 10), colors.textSecondary);
    if (points.length > 1) {
      _text(
        canvas,
        points.last.day,
        Offset(layout.xFor(points.length - 1), size.height - 10),
        colors.textSecondary,
        align: _Align.right,
      );
    }

    // Crosshair under the marks.
    if (hover != null) {
      final x = layout.xFor(hover!);
      canvas.drawLine(
        Offset(x, plot.top),
        Offset(x, layout.hasUnranked ? layout.unrankedY + 6 : plot.bottom),
        Paint()
          ..color = colors.textSecondary.withValues(alpha: 0.6)
          ..strokeWidth = 1,
      );
    }

    // The line, broken on days that were not ranked.
    final line = Paint()
      ..color = colors.series
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    var open = false;
    for (var i = 0; i < points.length; i++) {
      if (points[i].position == null) {
        open = false;
        continue;
      }
      final o = layout.pointAt(i);
      open ? path.lineTo(o.dx, o.dy) : path.moveTo(o.dx, o.dy);
      open = true;
    }
    canvas.drawPath(path, line);

    // Markers: every day on short ranges, else the last and hovered days.
    final dense = points.length > 14;
    for (var i = 0; i < points.length; i++) {
      final isLast = i == points.length - 1;
      if (dense && !isLast && i != hover && points[i].position != null) continue;
      _marker(canvas, layout.pointAt(i), ranked: points[i].position != null, emphasized: i == hover);
    }

    // Value at the line end.
    final last = points.last;
    _text(
      canvas,
      last.position == null ? '-' : '#${last.position}',
      layout.pointAt(points.length - 1) + const Offset(10, 0),
      colors.textPrimary,
      bold: true,
    );

    if (hover != null) _tooltip(canvas, size, points[hover!], layout.pointAt(hover!));
  }

  void _marker(Canvas canvas, Offset at, {required bool ranked, required bool emphasized}) {
    final radius = emphasized ? 5.5 : 4.0;
    // A 2px ring in the surface color keeps markers legible on the line.
    canvas.drawCircle(at, radius + 2, Paint()..color = colors.surface);
    if (ranked) {
      canvas.drawCircle(at, radius, Paint()..color = colors.series);
    } else {
      canvas.drawCircle(
        at,
        radius - 1,
        Paint()
          ..color = colors.series
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _tooltip(Canvas canvas, Size size, RankingPoint point, Offset at) {
    final value = point.position != null
        ? 'Position ${point.position}'
        : point.searchedDepth == null
        ? 'Not ranked'
        : 'Not in top ${point.searchedDepth}';
    final painter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '${point.day}\n',
            style: textStyle.copyWith(color: colors.textSecondary),
          ),
          TextSpan(
            text: value,
            style: textStyle.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    const pad = 8.0;
    final w = painter.width + pad * 2;
    final h = painter.height + pad * 2;
    var left = at.dx + 12;
    if (left + w > size.width) left = at.dx - 12 - w;
    final top = (at.dy - h / 2).clamp(0.0, math.max(0.0, size.height - h)).toDouble();
    final box = RRect.fromRectAndRadius(Rect.fromLTWH(left, top, w, h), const Radius.circular(6));
    canvas.drawRRect(box.shift(const Offset(0, 1)), Paint()..color = const Color(0x22000000));
    canvas.drawRRect(box, Paint()..color = colors.surface);
    canvas.drawRRect(
      box,
      Paint()
        ..color = colors.grid
        ..style = PaintingStyle.stroke,
    );
    painter.paint(canvas, Offset(left + pad, top + pad));
  }

  void _text(Canvas canvas, String text, Offset at, Color color, {_Align align = _Align.left, bool bold = false}) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: textStyle.copyWith(color: color, fontWeight: bold ? FontWeight.w600 : null),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = switch (align) {
      _Align.left => at.dx,
      _Align.right => at.dx - painter.width,
    };
    painter.paint(canvas, Offset(dx, at.dy - painter.height / 2));
  }

  @override
  bool shouldRepaint(_RankingPainter old) =>
      old.hover != hover ||
      old.layout.points != layout.points ||
      old.colors != colors ||
      old.layout.size != layout.size;
}

enum _Align { left, right }
