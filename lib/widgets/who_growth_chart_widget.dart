import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/baby_tracking_models.dart';

/// Interactive WHO Child Growth Standards Percentile Chart Widget
/// Displays official WHO percentiles (P3, P15, P50 Median, P85, P97)
/// alongside the infant's actual growth trajectory.
class WhoGrowthChartWidget extends StatefulWidget {
  final List<BabyGrowthRecord> growthHistory;
  final GrowthMetric selectedMetric;
  final ValueChanged<GrowthMetric> onMetricChanged;

  const WhoGrowthChartWidget({
    super.key,
    required this.growthHistory,
    required this.selectedMetric,
    required this.onMetricChanged,
  });

  @override
  State<WhoGrowthChartWidget> createState() => _WhoGrowthChartWidgetState();
}

class _WhoGrowthChartWidgetState extends State<WhoGrowthChartWidget> {
  int? _selectedPointIndex;

  @override
  Widget build(BuildContext context) {
    const forestGreen = Color(0xFF2C3E2D);
    const sageGreen = Color(0xFF859567);
    const coralRose = Color(0xFFE07A7F);

    final history = widget.growthHistory;
    final latestRecord = history.isNotEmpty ? history.last : null;

    final String metricName;
    final String metricUnit;
    final double? latestValue;
    final int? latestPercentile;

    switch (widget.selectedMetric) {
      case GrowthMetric.weight:
        metricName = "Weight-for-age";
        metricUnit = "kg";
        latestValue = latestRecord?.weightKg;
        latestPercentile = latestRecord?.weightPercentile;
        break;
      case GrowthMetric.length:
        metricName = "Length-for-age";
        metricUnit = "cm";
        latestValue = latestRecord?.lengthCm;
        latestPercentile = latestRecord?.lengthPercentile;
        break;
      case GrowthMetric.headCircumference:
        metricName = "Head Circumference";
        metricUnit = "cm";
        latestValue = latestRecord?.headCircumferenceCm;
        latestPercentile = latestRecord?.headCircumferencePercentile;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Metric selector pills
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "WHO Growth Chart",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: forestGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: sageGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_rounded, size: 13, color: sageGreen),
                    const SizedBox(width: 4),
                    Text(
                      "WHO Standard",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: sageGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Segmented selector for Metric
          Container(
            height: 38,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EFE8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildMetricTab(GrowthMetric.weight, "Weight"),
                _buildMetricTab(GrowthMetric.length, "Length"),
                _buildMetricTab(GrowthMetric.headCircumference, "Head Circ."),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Current Percentile Highlight Banner
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metricName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B726E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          latestValue != null
                              ? "${latestValue.toStringAsFixed(1)} $metricUnit"
                              : "-- $metricUnit",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: forestGreen,
                          ),
                        ),
                        Container(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: coralRose.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            latestPercentile != null
                                ? "${latestPercentile}th Percentile"
                                : "No records yet",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: coralRose,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  "Normal Range (P15-P85)",
                  textAlign: TextAlign.end,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: sageGreen,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Custom Paint WHO Growth Chart
          SizedBox(
            height: 210,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onTapDown: (details) {
                    final tappedIndex = _findNearestPointIndex(
                      details.localPosition,
                      constraints.biggest,
                      widget.growthHistory,
                      widget.selectedMetric,
                    );
                    setState(() {
                      _selectedPointIndex = tappedIndex;
                    });
                  },
                  child: CustomPaint(
                    size: Size(constraints.maxWidth, 210),
                    painter: _WhoChartPainter(
                      metric: widget.selectedMetric,
                      history: widget.growthHistory,
                      selectedPointIndex: _selectedPointIndex,
                      forestGreen: forestGreen,
                      sageGreen: sageGreen,
                      coralRose: coralRose,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // X-Axis Month Indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text("0m", style: TextStyle(fontSize: 10, color: Color(0xFF8C938E), fontWeight: FontWeight.bold)),
              Text("2m", style: TextStyle(fontSize: 10, color: Color(0xFF8C938E), fontWeight: FontWeight.bold)),
              Text("4m", style: TextStyle(fontSize: 10, color: Color(0xFF8C938E), fontWeight: FontWeight.bold)),
              Text("6m", style: TextStyle(fontSize: 10, color: Color(0xFF8C938E), fontWeight: FontWeight.bold)),
              Text("8m", style: TextStyle(fontSize: 10, color: Color(0xFF8C938E), fontWeight: FontWeight.bold)),
              Text("10m", style: TextStyle(fontSize: 10, color: Color(0xFF8C938E), fontWeight: FontWeight.bold)),
              Text("12m", style: TextStyle(fontSize: 10, color: Color(0xFF8C938E), fontWeight: FontWeight.bold)),
            ],
          ),

          const SizedBox(height: 16),

          // Legend
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              _buildLegendItem(
                color: coralRose,
                isLine: true,
                label: "Baby's Curve",
              ),
              _buildLegendItem(
                color: forestGreen.withValues(alpha: 0.6),
                isLine: true,
                label: "P50 Median",
              ),
              _buildLegendItem(
                color: sageGreen.withValues(alpha: 0.35),
                isLine: false,
                label: "Healthy Zone (P15-P85)",
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTab(GrowthMetric metric, String title) {
    final isSelected = widget.selectedMetric == metric;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          widget.onMetricChanged(metric);
          setState(() {
            _selectedPointIndex = null;
          });
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected
                    ? const Color(0xFF2C3E2D)
                    : const Color(0xFF7A827D),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required bool isLine,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isLine ? 14 : 10,
          height: isLine ? 3 : 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(isLine ? 2 : 3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6B726E),
          ),
        ),
      ],
    );
  }

  int? _findNearestPointIndex(
    Offset touchOffset,
    Size size,
    List<BabyGrowthRecord> history,
    GrowthMetric metric,
  ) {
    if (history.isEmpty) return null;

    final chartLeft = 28.0;
    final chartRight = size.width - 12.0;
    final chartWidth = chartRight - chartLeft;

    int nearestIdx = 0;
    double minDistance = double.infinity;

    for (int i = 0; i < history.length; i++) {
      final month = history[i].month;
      final x = chartLeft + (month / 12.0) * chartWidth;
      final distance = (touchOffset.dx - x).abs();
      if (distance < minDistance) {
        minDistance = distance;
        nearestIdx = i;
      }
    }

    if (minDistance < 35) {
      return nearestIdx;
    }
    return null;
  }
}

class _WhoChartPainter extends CustomPainter {
  final GrowthMetric metric;
  final List<BabyGrowthRecord> history;
  final int? selectedPointIndex;
  final Color forestGreen;
  final Color sageGreen;
  final Color coralRose;

  _WhoChartPainter({
    required this.metric,
    required this.history,
    required this.selectedPointIndex,
    required this.forestGreen,
    required this.sageGreen,
    required this.coralRose,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final chartLeft = 28.0;
    final chartRight = size.width - 12.0;
    final chartTop = 15.0;
    final chartBottom = size.height - 18.0;

    final chartWidth = chartRight - chartLeft;
    final chartHeight = chartBottom - chartTop;

    // Y-Axis Range depending on metric
    final double minY;
    final double maxY;
    switch (metric) {
      case GrowthMetric.weight:
        minY = 2.0;
        maxY = 13.0;
        break;
      case GrowthMetric.length:
        minY = 44.0;
        maxY = 83.0;
        break;
      case GrowthMetric.headCircumference:
        minY = 30.0;
        maxY = 50.0;
        break;
    }

    double scaleX(double month) => chartLeft + (month / 12.0) * chartWidth;
    double scaleY(double val) =>
        chartBottom - ((val - minY) / (maxY - minY)) * chartHeight;

    // 1. Draw horizontal gridlines & labels
    final gridPaint = Paint()
      ..color = const Color(0xFFF0EBE1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const gridDivisions = 4;
    for (int i = 0; i <= gridDivisions; i++) {
      final yVal = minY + (i / gridDivisions) * (maxY - minY);
      final yPos = scaleY(yVal);
      canvas.drawLine(Offset(chartLeft, yPos), Offset(chartRight, yPos), gridPaint);

      // Y-axis text label
      final textSpan = TextSpan(
        text: yVal.toStringAsFixed(0),
        style: const TextStyle(
          color: Color(0xFF9E9E9E),
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(chartLeft - textPainter.width - 5, yPos - textPainter.height / 2),
      );
    }

    // 2. Draw WHO Percentile Envelope Bands
    final whoData = _getWhoMap();
    final p3Points = <Offset>[];
    final p15Points = <Offset>[];
    final p50Points = <Offset>[];
    final p85Points = <Offset>[];
    final p97Points = <Offset>[];

    for (int m = 0; m <= 12; m++) {
      final percentiles = whoData[m] ?? whoData[12]!;
      final x = scaleX(m.toDouble());
      p3Points.add(Offset(x, scaleY(percentiles[0])));
      p15Points.add(Offset(x, scaleY(percentiles[1])));
      p50Points.add(Offset(x, scaleY(percentiles[2])));
      p85Points.add(Offset(x, scaleY(percentiles[3])));
      p97Points.add(Offset(x, scaleY(percentiles[4])));
    }

    // Shaded Band between P15 and P85 (Normal Growth Zone)
    final normalBandPath = Path();
    normalBandPath.moveTo(p15Points.first.dx, p15Points.first.dy);
    for (int i = 1; i < p15Points.length; i++) {
      normalBandPath.lineTo(p15Points[i].dx, p15Points[i].dy);
    }
    for (int i = p85Points.length - 1; i >= 0; i--) {
      normalBandPath.lineTo(p85Points[i].dx, p85Points[i].dy);
    }
    normalBandPath.close();

    final normalBandPaint = Paint()
      ..color = sageGreen.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawPath(normalBandPath, normalBandPaint);

    // Light Shaded Outer Band (P3 to P15, P85 to P97)
    final outerLowerPath = Path();
    outerLowerPath.moveTo(p3Points.first.dx, p3Points.first.dy);
    for (int i = 1; i < p3Points.length; i++) {
      outerLowerPath.lineTo(p3Points[i].dx, p3Points[i].dy);
    }
    for (int i = p15Points.length - 1; i >= 0; i--) {
      outerLowerPath.lineTo(p15Points[i].dx, p15Points[i].dy);
    }
    outerLowerPath.close();
    canvas.drawPath(
      outerLowerPath,
      Paint()
        ..color = sageGreen.withValues(alpha: 0.05)
        ..style = PaintingStyle.fill,
    );

    final outerUpperPath = Path();
    outerUpperPath.moveTo(p85Points.first.dx, p85Points.first.dy);
    for (int i = 1; i < p85Points.length; i++) {
      outerUpperPath.lineTo(p85Points[i].dx, p85Points[i].dy);
    }
    for (int i = p97Points.length - 1; i >= 0; i--) {
      outerUpperPath.lineTo(p97Points[i].dx, p97Points[i].dy);
    }
    outerUpperPath.close();
    canvas.drawPath(
      outerUpperPath,
      Paint()
        ..color = sageGreen.withValues(alpha: 0.05)
        ..style = PaintingStyle.fill,
    );

    // 3. Draw WHO Median Line (P50)
    final p50Path = Path();
    p50Path.moveTo(p50Points.first.dx, p50Points.first.dy);
    for (int i = 1; i < p50Points.length; i++) {
      p50Path.lineTo(p50Points[i].dx, p50Points[i].dy);
    }
    final p50Paint = Paint()
      ..color = forestGreen.withValues(alpha: 0.50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(p50Path, p50Paint);

    // Percentile label on the right (P50)
    final p50Label = TextPainter(
      text: const TextSpan(
        text: "P50",
        style: TextStyle(
          color: Color(0xFF859567),
          fontSize: 8.5,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    p50Label.paint(
      canvas,
      Offset(chartRight - p50Label.width - 2, p50Points.last.dy - 12),
    );

    // 4. Draw Baby's Actual Trajectory Curve
    if (history.isNotEmpty) {
      final babyOffsets = <Offset>[];
      for (final rec in history) {
        final double val;
        switch (metric) {
          case GrowthMetric.weight:
            val = rec.weightKg;
            break;
          case GrowthMetric.length:
            val = rec.lengthCm;
            break;
          case GrowthMetric.headCircumference:
            val = rec.headCircumferenceCm;
            break;
        }
        babyOffsets.add(Offset(scaleX(rec.month.toDouble()), scaleY(val)));
      }

      // Draw smooth line
      final babyPath = Path();
      babyPath.moveTo(babyOffsets.first.dx, babyOffsets.first.dy);
      for (int i = 1; i < babyOffsets.length; i++) {
        babyPath.lineTo(babyOffsets[i].dx, babyOffsets[i].dy);
      }

      // Drop shadow for line
      final babyShadowPaint = Paint()
        ..color = coralRose.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(babyPath, babyShadowPaint);

      final babyLinePaint = Paint()
        ..color = coralRose
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(babyPath, babyLinePaint);

      // Draw measurement nodes
      for (int i = 0; i < babyOffsets.length; i++) {
        final pt = babyOffsets[i];
        final isLast = i == babyOffsets.length - 1;
        final isSelected = selectedPointIndex == i;

        // Outer glow on selected or last
        if (isLast || isSelected) {
          canvas.drawCircle(
            pt,
            8.0,
            Paint()..color = coralRose.withValues(alpha: 0.25),
          );
        }

        // Coral outer ring
        canvas.drawCircle(pt, 5.0, Paint()..color = coralRose);
        // White core
        canvas.drawCircle(pt, 2.5, Paint()..color = Colors.white);

        // Tooltip popup if selected
        if (isSelected) {
          final rec = history[i];
          final double val = metric == GrowthMetric.weight
              ? rec.weightKg
              : metric == GrowthMetric.length
                  ? rec.lengthCm
                  : rec.headCircumferenceCm;
          final int pct = metric == GrowthMetric.weight
              ? rec.weightPercentile
              : metric == GrowthMetric.length
                  ? rec.lengthPercentile
                  : rec.headCircumferencePercentile;

          final tooltipText =
              "M${rec.month}: ${val.toStringAsFixed(1)} ($pct%)";
          final tp = TextPainter(
            text: TextSpan(
              text: tooltipText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();

          final bubbleWidth = tp.width + 12;
          final bubbleHeight = tp.height + 8;
          final bubbleRect = RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(pt.dx, pt.dy - 22),
              width: bubbleWidth,
              height: bubbleHeight,
            ),
            const Radius.circular(8),
          );

          canvas.drawRRect(
            bubbleRect,
            Paint()..color = const Color(0xFF2C3E2D),
          );
          tp.paint(
            canvas,
            Offset(
              bubbleRect.center.dx - tp.width / 2,
              bubbleRect.center.dy - tp.height / 2,
            ),
          );
        }
      }
    }
  }

  Map<int, List<double>> _getWhoMap() {
    switch (metric) {
      case GrowthMetric.weight:
        return WhoGrowthStandards.weightPercentiles;
      case GrowthMetric.length:
        return WhoGrowthStandards.lengthPercentiles;
      case GrowthMetric.headCircumference:
        return WhoGrowthStandards.headCircumferencePercentiles;
    }
  }

  @override
  bool shouldRepaint(covariant _WhoChartPainter oldDelegate) {
    return oldDelegate.metric != metric ||
        oldDelegate.history != history ||
        oldDelegate.selectedPointIndex != selectedPointIndex;
  }
}
