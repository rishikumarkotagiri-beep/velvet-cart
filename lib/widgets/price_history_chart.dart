import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' as intl;
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/velvet_theme.dart';

class PriceHistoryChart extends StatefulWidget {
  final List<PricePoint> history;
  final double averagePrice;
  final double lowestEverPrice;
  final VelvetPalette palette;

  const PriceHistoryChart({
    super.key,
    required this.history,
    required this.averagePrice,
    required this.lowestEverPrice,
    required this.palette,
  });

  @override
  State<PriceHistoryChart> createState() => _PriceHistoryChartState();
}

class _PriceHistoryChartState extends State<PriceHistoryChart> {
  int _daysWindow = 90;
  int? _selectedIdx;

  List<PricePoint> get _visiblePoints {
    if (widget.history.length <= _daysWindow) return widget.history;
    return widget.history.sublist(widget.history.length - _daysWindow);
  }

  void _updateSelection(Offset localPos, double width) {
    final pts = _visiblePoints;
    if (pts.isEmpty || width <= 0) return;
    const leftPad = 48.0;
    final chartW = max(1.0, width - leftPad);
    final clamped = ((localPos.dx - leftPad) / chartW).clamp(0.0, 1.0);
    final idx = (clamped * (pts.length - 1)).round();
    setState(() => _selectedIdx = idx);
  }

  @override
  Widget build(BuildContext context) {
    final pts = _visiblePoints;
    if (pts.isEmpty) return const SizedBox.shrink();

    final idx = (_selectedIdx ?? pts.length - 1).clamp(0, pts.length - 1);
    final selectedPoint = pts[idx];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  intl.DateFormat('dd MMM yyyy').format(selectedPoint.date),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: widget.palette.textSecondary,
                  ),
                ),
                Text(
                  AppState.formatInr(selectedPoint.price),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: widget.palette.primaryDark,
                  ),
                ),
              ],
            ),
            const Spacer(),
            _WindowChip(
              label: '30D',
              selected: _daysWindow == 30,
              palette: widget.palette,
              onTap: () => setState(() {
                _daysWindow = 30;
                _selectedIdx = null;
              }),
            ),
            const SizedBox(width: 6),
            _WindowChip(
              label: '60D',
              selected: _daysWindow == 60,
              palette: widget.palette,
              onTap: () => setState(() {
                _daysWindow = 60;
                _selectedIdx = null;
              }),
            ),
            const SizedBox(width: 6),
            _WindowChip(
              label: '90D',
              selected: _daysWindow == 90,
              palette: widget.palette,
              onTap: () => setState(() {
                _daysWindow = 90;
                _selectedIdx = null;
              }),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              onTapDown: (d) =>
                  _updateSelection(d.localPosition, constraints.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _updateSelection(d.localPosition, constraints.maxWidth),
              child: SizedBox(
                height: 190,
                width: double.infinity,
                child: CustomPaint(
                  painter: _PriceChartPainter(
                    points: pts,
                    averagePrice: widget.averagePrice,
                    lowestPrice: widget.lowestEverPrice,
                    selectedIdx: idx,
                    palette: widget.palette,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _LegendDot(
              color: widget.palette.primary,
              label: 'Price Trend (Touch & drag to inspect)',
            ),
            _LegendDot(
              color: widget.palette.success,
              label: 'Lowest ${AppState.formatInr(widget.lowestEverPrice)}',
            ),
          ],
        ),
      ],
    );
  }
}

class _WindowChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VelvetPalette palette;
  final VoidCallback onTap;

  const _WindowChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? palette.primary : palette.softTint,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : palette.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}

class _PriceChartPainter extends CustomPainter {
  final List<PricePoint> points;
  final double averagePrice;
  final double lowestPrice;
  final int selectedIdx;
  final VelvetPalette palette;

  _PriceChartPainter({
    required this.points,
    required this.averagePrice,
    required this.lowestPrice,
    required this.selectedIdx,
    required this.palette,
  });

  String _compactInr(double val) {
    if (val >= 100000) return '₹${(val / 1000).round()}k';
    if (val >= 1000) {
      final k = val / 1000;
      return k == k.roundToDouble()
          ? '₹${k.round()}k'
          : '₹${k.toStringAsFixed(1)}k';
    }
    return '₹${val.round()}';
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    const leftPad = 48.0;
    const rightPad = 8.0;
    const topPad = 12.0;
    const bottomPad = 24.0;

    final chartWidth = max(1.0, size.width - leftPad - rightPad);
    final chartHeight = max(1.0, size.height - topPad - bottomPad);

    final prices = points.map((e) => e.price).toList();
    final minVal = min(prices.reduce(min), lowestPrice) * 0.95;
    final maxVal = max(prices.reduce(max), averagePrice) * 1.04;
    final span = max(1.0, maxVal - minVal);

    double yFor(double price) =>
        topPad + chartHeight - ((price - minVal) / span) * chartHeight;
    double xFor(int idx) => leftPad + (idx / (points.length - 1)) * chartWidth;

    // Horizontal gridlines & crisp Y-axis ₹ ticks
    final gridPaint = Paint()
      ..color = palette.border.withValues(alpha: 0.65)
      ..strokeWidth = 1;
    final labelStyle = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      color: palette.textSecondary.withValues(alpha: 0.8),
    );

    for (int i = 0; i <= 3; i++) {
      final frac = i / 3.0;
      final y = topPad + chartHeight * frac;
      final priceTick = maxVal - span * frac;
      canvas.drawLine(Offset(leftPad, y), Offset(size.width - rightPad, y), gridPaint);

      final tp = TextPainter(
        text: TextSpan(text: _compactInr(priceTick), style: labelStyle),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    // X-axis date labels
    final xIndices = [0, points.length ~/ 2, points.length - 1];
    for (final xi in xIndices) {
      final dtText = xi == points.length - 1
          ? 'Today'
          : intl.DateFormat('d MMM').format(points[xi].date);
      final tp = TextPainter(
        text: TextSpan(text: dtText, style: labelStyle),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      final x = (xFor(xi) - tp.width / 2)
          .clamp(leftPad, size.width - rightPad - tp.width);
      tp.paint(canvas, Offset(x, size.height - bottomPad + 6));
    }

    // Dashed lowest-ever baseline
    final lowY = yFor(lowestPrice);
    final lowPaint = Paint()
      ..color = palette.success.withValues(alpha: 0.75)
      ..strokeWidth = 1.3;
    for (double x = leftPad; x < size.width - rightPad; x += 9) {
      canvas.drawLine(
          Offset(x, lowY), Offset(min(x + 5, size.width - rightPad), lowY), lowPaint);
    }

    // Smooth curve sampled cleanly across key points so graph looks sleek & non-jagged
    final smoothed = List<double>.generate(points.length, (i) {
      if (i == 0 || i == points.length - 1) return points[i].price;
      final a = points[max(0, i - 1)].price;
      final b = points[i].price;
      final c = points[min(points.length - 1, i + 1)].price;
      return (a + b * 2 + c) / 4.0;
    });

    final step = max(1, (points.length / 18).floor());
    final anchorIdx = <int>[];
    for (int i = 0; i < points.length - 1; i += step) {
      anchorIdx.add(i);
    }
    anchorIdx.add(points.length - 1);

    final linePath = Path();
    final fillPath = Path();
    for (int k = 0; k < anchorIdx.length; k++) {
      final i = anchorIdx[k];
      final x = xFor(i);
      final y = yFor(smoothed[i]);
      if (k == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, topPad + chartHeight);
        fillPath.lineTo(x, y);
      } else {
        final prevI = anchorIdx[k - 1];
        final prevX = xFor(prevI);
        final prevY = yFor(smoothed[prevI]);
        final midX = (prevX + x) / 2;
        linePath.cubicTo(midX, prevY, midX, y, x, y);
        fillPath.cubicTo(midX, prevY, midX, y, x, y);
      }
    }
    fillPath.lineTo(xFor(points.length - 1), topPad + chartHeight);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          palette.primary.withValues(alpha: 0.25),
          palette.primary.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = palette.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, strokePaint);

    // Selected indicator
    final safeIdx = selectedIdx.clamp(0, points.length - 1);
    final selX = xFor(safeIdx);
    final selY = yFor(smoothed[safeIdx]);
    canvas.drawLine(
      Offset(selX, topPad),
      Offset(selX, topPad + chartHeight),
      Paint()
        ..color = palette.primary.withValues(alpha: 0.32)
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(
      Offset(selX, selY),
      8,
      Paint()..color = palette.primary.withValues(alpha: 0.22),
    );
    canvas.drawCircle(Offset(selX, selY), 5, Paint()..color = Colors.white);
    canvas.drawCircle(
        Offset(selX, selY), 3.2, Paint()..color = palette.primaryDark);
  }

  @override
  bool shouldRepaint(covariant _PriceChartPainter oldDelegate) =>
      oldDelegate.selectedIdx != selectedIdx ||
      oldDelegate.points != points ||
      oldDelegate.palette.id != palette.id;
}
