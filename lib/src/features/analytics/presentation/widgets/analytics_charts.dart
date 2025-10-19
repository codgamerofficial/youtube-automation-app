import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../providers/analytics_provider.dart';

class AnalyticsCharts extends StatelessWidget {
  final List<ChartDataPoint> viewsData;
  final List<ChartDataPoint> subscribersData;
  final String timeRange;

  const AnalyticsCharts({
    super.key,
    required this.viewsData,
    required this.subscribersData,
    required this.timeRange,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance Trends',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Views Chart
            Text(
              'Daily Views',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: LineChart(
                _buildViewsChart(),
              ),
            ),

            const SizedBox(height: 24),

            // Subscribers Chart
            Text(
              'Subscriber Growth',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: LineChart(
                _buildSubscribersChart(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildViewsChart() {
    return LineChartData(
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              if (value.toInt() % 5 == 0) {
                final date = viewsData[value.toInt()].date;
                return Text(
                  '${date.day}/${date.month}',
                  style: const TextStyle(fontSize: 10),
                );
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: true),
      lineBarsData: [
        LineChartBarData(
          spots: viewsData.asMap().entries.map((entry) {
            return FlSpot(entry.key.toDouble(), entry.value.value.toDouble());
          }).toList(),
          isCurved: true,
          color: Colors.blue,
          barWidth: 3,
          belowBarData: BarAreaData(
            show: true,
            color: Colors.blue.withOpacity(0.1),
          ),
          dotData: FlDotData(show: false),
        ),
      ],
    );
  }

  LineChartData _buildSubscribersChart() {
    return LineChartData(
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              if (value.toInt() % 5 == 0) {
                final date = subscribersData[value.toInt()].date;
                return Text(
                  '${date.day}/${date.month}',
                  style: const TextStyle(fontSize: 10),
                );
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: true),
      lineBarsData: [
        LineChartBarData(
          spots: subscribersData.asMap().entries.map((entry) {
            return FlSpot(entry.key.toDouble(), entry.value.value.toDouble());
          }).toList(),
          isCurved: true,
          color: Colors.green,
          barWidth: 3,
          belowBarData: BarAreaData(
            show: true,
            color: Colors.green.withOpacity(0.1),
          ),
          dotData: FlDotData(show: false),
        ),
      ],
    );
  }
}