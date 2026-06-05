import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';

class TrendLineChart extends StatelessWidget {
  final List<MapEntry<int, int>> trendData;

  const TrendLineChart({
    super.key,
    required this.trendData,
  });

  @override
  Widget build(BuildContext context) {
    if (trendData.isEmpty) {
      return Center(
        child: Text(
          'No trend data available.',
          style: GoogleFonts.outfit(color: const Color(0xFF64748B)),
        ),
      );
    }

    // Prepare data spots
    final spots = trendData.map((e) => FlSpot(e.key.toDouble(), e.value.toDouble())).toList();

    // Calculate boundary values
    final minX = trendData.first.key.toDouble();
    final maxX = trendData.last.key.toDouble();
    
    double maxY = 1.0;
    for (var entry in trendData) {
      if (entry.value > maxY) {
        maxY = entry.value.toDouble();
      }
    }
    // Give some padding at the top of the chart
    maxY = (maxY * 1.25).ceilToDouble();

    // Determine grid line intervals
    double xInterval = 1.0;
    final yearSpan = maxX - minX;
    if (yearSpan > 15) {
      xInterval = 4.0;
    } else if (yearSpan > 8) {
      xInterval = 2.0;
    }

    final double yInterval = (maxY / 4).ceilToDouble();

    return Padding(
      padding: const EdgeInsets.only(right: 20, left: 10, top: 10, bottom: 10),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: yInterval > 0 ? yInterval : 1,
            verticalInterval: xInterval,
            getDrawingHorizontalLine: (value) => const FlLine(
              color: Color(0xFF334155),
              strokeWidth: 1,
            ),
            getDrawingVerticalLine: (value) => const FlLine(
              color: Color(0xFF1E293B),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: xInterval,
                getTitlesWidget: (value, meta) {
                  // Only display years within bounds and as integers
                  if (value < minX || value > maxX) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    space: 8,
                    child: Text(
                      value.toInt().toString(),
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF94A3B8),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: yInterval > 0 ? yInterval : 1,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  return SideTitleWidget(
                    meta: meta,
                    space: 8,
                    child: Text(
                      value.toInt().toString(),
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF94A3B8),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: const Color(0xFF334155),
              width: 1,
            ),
          ),
          minX: minX,
          maxX: maxX,
          minY: 0,
          maxY: maxY,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (touchedSpot) => const Color(0xFF1E293B),
              tooltipBorder: const BorderSide(color: Color(0xFF475569), width: 1),
              tooltipBorderRadius: BorderRadius.circular(8),
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((LineBarSpot touchedSpot) {
                  return LineTooltipItem(
                    'Year: ${touchedSpot.x.toInt()}\nPapers: ${touchedSpot.y.toInt()}',
                    GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList();
              },
            ),
            handleBuiltInTouches: true,
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: spots.length > 1,
              color: const Color(0xFF0D9488), // Teal-600
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: spots.length < 10,
                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                  radius: 4,
                  color: const Color(0xFF2DD4BF), // Teal-400
                  strokeWidth: 2,
                  strokeColor: const Color(0xFF1E293B),
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF0D9488).withValues(alpha: 0.4),
                    const Color(0xFF0D9488).withValues(alpha: 0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
