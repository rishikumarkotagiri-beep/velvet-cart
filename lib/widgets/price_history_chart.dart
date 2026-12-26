import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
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
    final clamped = (localPos.dx / width).clamp(0.0, 1.0);
    final idx = (clamped * (pts.length - 1)).round();
    setState(() => _selectedIdx = idx);
  }

  @override
  Widget build(BuildContext context) {
    final pts = _visiblePoints;
    if (pts.isEmpty) return const SizedBox.shrink();

    final selectedPoint =
        _selectedIdx != null && _selectedIdx! < pts.length
            ? pts[_selectedIdx!]
            : pts.last;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('dd MMM yyyy').format(selectedPoint.date),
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
                height: 175,
                width: double.infinity,
                child: CustomPaint(
                  painter: _PriceChartPainter(
                    points: pts,
                    averagePrice: widget.averagePrice,
                    lowestPrice: widget.lowestEverPrice,
                    selectedIdx: _selectedIdx ?? pts.length - 1,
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
              label: 'Price Trend (Drag to inspect)',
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

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final prices = points.map((e) => e.price).toList();
    final minVal = min(prices.reduce(min), lowestPrice) * 0.96;
    final maxVal = max(prices.reduce(max), averagePrice) * 1.04;
    final span = max(1.0, maxVal - minVal);

    const topPad = 14.0;
    const bottomPad = 14.0;
    final chartHeight = size.height - topPad - bottomPad;

    double yFor(double price) =>
        topPad + chartHeight - ((price - minVal) / span) * chartHeight;
    double xFor(int idx) => (idx / (points.length - 1)) * size.width;

    // Subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = palette.border.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final y = topPad + (chartHeight / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Dashed lowest-ever baseline
    final lowY = yFor(lowestPrice);
    final lowPaint = Paint()
      ..color = palette.success.withValues(alpha: 0.7)
      ..strokeWidth = 1.4;
    for (double x = 0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, lowY), Offset(min(x + 5, size.width), lowY), lowPaint);
    }

    // Dashed average baseline
    final avgY = yFor(averagePrice);
    final avgPaint = Paint()
      ..color = palette.secondary.withValues(alpha: 0.7)
      ..strokeWidth = 1.2;
    for (double x = 0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, avgY), Offset(min(x + 4, size.width), avgY), avgPaint);
    }

    // Smooth path
    final linePath = Path();
    final fillPath = Path();
    for (int i = 0; i < points.length; i++) {
      final x = xFor(i);
      final y = yFor(points[i].price);
      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        final prevX = xFor(i - 1);
        final prevY = yFor(points[i - 1].price);
        final midX = (prevX + x) / 2;
        linePath.cubicTo(midX, prevY, midX, y, x, y);
        fillPath.cubicTo(midX, prevY, midX, y, x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          palette.primary.withValues(alpha: 0.28),
          palette.primary.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = palette.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, strokePaint);

    // Selected indicator
    final selX = xFor(selectedIdx.clamp(0, points.length - 1));
    final selY = yFor(points[selectedIdx.clamp(0, points.length - 1)].price);
    canvas.drawLine(
      Offset(selX, topPad),
      Offset(selX, size.height - bottomPad),
      Paint()
        ..color = palette.primary.withValues(alpha: 0.35)
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(
      Offset(selX, selY),
      7,
      Paint()..color = palette.primary.withValues(alpha: 0.25),
    );
    canvas.drawCircle(Offset(selX, selY), 4.5, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(selX, selY), 3, Paint()..color = palette.primaryDark);
  }

  @override
  bool shouldRepaint(covariant _PriceChartPainter oldDelegate) =>
      oldDelegate.selectedIdx != selectedIdx ||
      oldDelegate.points != points ||
      oldDelegate.palette.id != palette.id;
}
