import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../models/market_chart.dart';
import '../../../../core/app_theme.dart';
import '../../../../utils/formatters.dart';

class PriceChart extends StatelessWidget {
  final MarketChart? marketChart;
  final bool isPositive;

  const PriceChart({
    super.key,
    required this.marketChart,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    if (marketChart == null || marketChart!.prices.isEmpty) {
      return Container(
        height: 250,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  'Loading chart...',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final prices = marketChart!.prices;
    final spots = prices.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        entry.value.price,
      );
    }).toList();

    final minPrice = prices.map((p) => p.price).reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.map((p) => p.price).reduce((a, b) => a > b ? a : b);
    final priceRange = maxPrice - minPrice;

    return Container(
      height: 250,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: priceRange / 4,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: AppTheme.surfaceColor,
                    strokeWidth: 1,
                  );
                },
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
                    interval: (spots.length / 4).ceilToDouble(),
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() >= prices.length) {
                        return const SizedBox.shrink();
                      }
                      final date = prices[value.toInt()].timestamp;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${date.month}/${date.day}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 50,
                    interval: priceRange / 4,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        Formatters.formatCurrency(value),
                        style: Theme.of(context).textTheme.bodySmall,
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: spots.length.toDouble() - 1,
              minY: minPrice - (priceRange * 0.1),
              maxY: maxPrice + (priceRange * 0.1),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        (isPositive
                                ? AppTheme.successColor
                                : AppTheme.errorColor)
                            .withOpacity(0.3),
                        (isPositive
                                ? AppTheme.successColor
                                : AppTheme.errorColor)
                            .withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      if (spot.spotIndex >= prices.length) {
                        return null;
                      }
                      final price = prices[spot.spotIndex];
                      return LineTooltipItem(
                        '${Formatters.formatPrice(price.price)}\n${Formatters.formatDate(price.timestamp)}',
                        Theme.of(context).textTheme.bodySmall!.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      );
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}