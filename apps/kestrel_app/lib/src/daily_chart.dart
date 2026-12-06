import 'dart:math' as math;

import 'package:kestrel_core/kestrel_core.dart';
import 'package:material_ui/material_ui.dart';

import 'ranking_chart.dart' show ChartColors;

/// One metric per day as bars, one series per chart. Dashboards show
/// several of these side by side, each with its own axis, rather than
/// mixing units on one chart. Missing days are gaps, not zero.
class DailyChart extends StatefulWidget {
  const DailyChart({super.key, required this.series, required this.from, required this.to, required this.format});

  final DailySeries series;
  final String from;
  final String to;

  /// Formats axis and tooltip values.
  final String Function(double) format;

  @override
  State<DailyChart> createState() => _DailyChartState();
}

class _DailyChartState extends State<DailyChart> {
  int? _hover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ChartColors.of(theme.brightness).onSurface(theme.colorScheme.surfaceContainerLow);
    final style = theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, 180);
        final layout = _BarLayout(widget.series, widget.from, widget.to, size, widget.format);
        return MouseRegion(
          onHover: (e) => setState(() => _hover = layout.dayAt(e.localPosition.dx)),
          onExit: (_) => setState(() => _hover = null),
          child: GestureDetector(
            onTapDown: (d) => setState(() => _hover = layout.dayAt(d.localPosition.dx)),
            child: Semantics(
              label: _summary(),
              child: CustomPaint(size: size, painter: _BarPainter(layout, colors, style, _hover)),
            ),
          ),
        );
      },
    );
  }

  String _summary() {
    final s = widget.series;
    if (s.isEmpty) return '${s.label}: no data from ${widget.from} to ${widget.to}';
    final total = s.points.fold<double>(0, (a, p) => a + p.value);
    return '${s.label} from ${widget.from} to ${widget.to}, ${s.points.length} days with data, '
        'total ${widget.format(total)}.';
  }
}

class _BarLayout {
  _BarLayout(this.series, String from, String to, this.size, this.format) {
    first = DateTime.parse(from);
    days = DateTime.parse(to).difference(first).inDays + 1;
    values = {for (final p in series.points) DateTime.parse(p.day).difference(first).inDays: p.value};
    final top = values.isEmpty ? 1.0 : values.values.reduce(math.max);
    step = _niceStep(top <= 0 ? 1 : top / 4);
    maxValue = math.max(step, step * (top / step).ceil());
    final labelWidth = _labelWidth();
    plot = Rect.fromLTRB(labelWidth + 8, 8, size.width - 8, size.height - 22);
  }

  final DailySeries series;
  final Size size;
  final String Function(double) format;
  late final DateTime first;
  late final int days;
  late final Map<int, double> values;
  late final double step;
  late final double maxValue;
  late final Rect plot;

  static double _niceStep(double raw) {
    final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    for (final m in [1, 2, 2.5, 5, 10]) {
      if (raw <= m * magnitude) return m * magnitude;
    }
    return 10 * magnitude;
  }

  double _labelWidth() =>
      [for (var v = 0.0; v <= maxValue + step / 2; v += step) format(v).length].reduce(math.max) * 6.5;

  double get slot => plot.width / days;

  double xFor(int day) => plot.left + slot * (day + 0.5);
  double yFor(double v) => plot.bottom - plot.height * (v / maxValue);

  int? dayAt(double x) {
    if (x < plot.left || x > plot.right) return null;
    return ((x - plot.left) / slot).floor().clamp(0, days - 1);
  }

  String dayLabel(int day) {
    final d = first.add(Duration(days: day));
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.layout, this.colors, this.style, this.hover);

  final _BarLayout layout;
  final ChartColors colors;
  final TextStyle style;
  final int? hover;

  void _text(
    Canvas canvas,
    String text,
    Offset at, {
    Color? color,
    TextAlign align = TextAlign.left,
    bool bold = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(color: color ?? colors.textSecondary, fontWeight: bold ? FontWeight.w600 : null),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = switch (align) {
      TextAlign.right => at.dx - painter.width,
      TextAlign.center => at.dx - painter.width / 2,
      _ => at.dx,
    };
    painter.paint(canvas, Offset(dx, at.dy - painter.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final l = layout;
    final grid = Paint()
      ..color = colors.grid
      ..strokeWidth = 1;
    for (var v = 0.0; v <= l.maxValue + l.step / 2; v += l.step) {
      final y = l.yFor(v);
      canvas.drawLine(Offset(l.plot.left, y), Offset(l.plot.right, y), grid);
      _text(canvas, l.format(v), Offset(l.plot.left - 6, y), align: TextAlign.right);
    }
    _text(canvas, l.dayLabel(0), Offset(l.plot.left, size.height - 8));
    if (l.days > 1) {
      _text(canvas, l.dayLabel(l.days - 1), Offset(l.plot.right, size.height - 8), align: TextAlign.right);
    }

    if (l.values.isEmpty) {
      _text(canvas, 'No data for this period', l.plot.center, align: TextAlign.center);
      return;
    }
    final width = math.max(1.0, math.min(24.0, l.slot * 0.7));
    final bar = Paint()..color = colors.series;
    final dim = Paint()..color = colors.series.withValues(alpha: 0.45);
    for (final e in l.values.entries) {
      final x = l.xFor(e.key);
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTRB(x - width / 2, l.yFor(e.value), x + width / 2, l.plot.bottom),
        topLeft: const Radius.circular(2),
        topRight: const Radius.circular(2),
      );
      canvas.drawRRect(rect, hover == null || hover == e.key ? bar : dim);
    }

    final h = hover;
    if (h != null) {
      final value = l.values[h];
      final label = '${l.dayLabel(h)}  ${value == null ? 'no data' : l.format(value)}';
      final x = l.xFor(h);
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: style.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final box = Rect.fromLTWH(
        (x - painter.width / 2 - 6).clamp(l.plot.left, math.max(l.plot.left, l.plot.right - painter.width - 12)),
        l.plot.top,
        painter.width + 12,
        painter.height + 8,
      );
      canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(4)), Paint()..color = colors.surface);
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(4)),
        Paint()
          ..color = colors.grid
          ..style = PaintingStyle.stroke,
      );
      painter.paint(canvas, Offset(box.left + 6, box.top + 4));
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.layout.series != layout.series || old.hover != hover || old.colors.surface != colors.surface;
}
