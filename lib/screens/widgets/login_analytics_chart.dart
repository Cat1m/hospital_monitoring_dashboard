import 'package:flutter/material.dart';
import 'package:hospital_monitoring_dashboard/providers/dashboard_provider.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

class LoginAnalyticsChart extends StatelessWidget {
  const LoginAnalyticsChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        return Card(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.login, color: Color(0xFF00BCD4)),
                    const SizedBox(width: 12),
                    const Text(
                      'Phân tích đăng nhập',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    if (provider.isLoadingLogin)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                if (provider.loginAnalytics != null) ...[
                  // Summary stats
                  Row(
                    children: [
                      _buildStat(
                        'Tổng',
                        provider.loginAnalytics!.totalLogins.toString(),
                        const Color(0xFF00BCD4),
                      ),
                      const SizedBox(width: 24),
                      _buildStat(
                        'Thành công',
                        provider.loginAnalytics!.successfulLogins.toString(),
                        const Color(0xFF4CAF50),
                      ),
                      const SizedBox(width: 24),
                      _buildStat(
                        'Thất bại',
                        provider.loginAnalytics!.failedLogins.toString(),
                        const Color(0xFFF44336),
                      ),
                      const SizedBox(width: 24),
                      _buildStat(
                        'Tỷ lệ',
                        '${provider.loginAnalytics!.successRate.toStringAsFixed(1)}%',
                        const Color(0xFFFF9800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Chart - with safety checks
                  _buildChart(provider.loginAnalytics!.hourlyBreakdown),
                ] else if (!provider.isLoadingLogin) ...[
                  const Center(
                    child: Text(
                      'Không có dữ liệu',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChart(List<dynamic> hourlyBreakdown) {
    // Safety check for empty data
    if (hourlyBreakdown.isEmpty) {
      return const SizedBox(
        height: 250,
        child: Center(
          child: Text(
            'Chưa có dữ liệu theo giờ',
            style: TextStyle(color: Colors.white60),
          ),
        ),
      );
    }

    // Clean and validate data
    final validData =
        hourlyBreakdown
            .where(
              (data) => data != null && data.count != null && data.hour != null,
            )
            .where((data) => data.count >= 0) // Remove negative values
            .toList();

    if (validData.isEmpty) {
      return const SizedBox(
        height: 250,
        child: Center(
          child: Text(
            'Dữ liệu không hợp lệ',
            style: TextStyle(color: Colors.white60),
          ),
        ),
      );
    }

    // Calculate maxY safely
    final maxCount = validData
        .map((e) => (e.count as num).toDouble())
        .reduce((a, b) => a > b ? a : b);

    final chartMaxY =
        maxCount > 0 ? maxCount * 1.2 : 10.0; // Default if all are 0

    return SizedBox(
      height: 250,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: chartMaxY,
          minY: 0,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => Colors.black87,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                try {
                  final hour = group.x.toInt();
                  final count = rod.toY.toInt();
                  return BarTooltipItem(
                    '$hour:00\n$count lượt',
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                } catch (e) {
                  return null; // Return null if error
                }
              },
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  );
                },
              ),
            ),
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
                getTitlesWidget: (value, meta) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '${value.toInt()}h',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              bottom: BorderSide(color: Colors.white24, width: 1),
              left: BorderSide(color: Colors.white24, width: 1),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawHorizontalLine: true,
            drawVerticalLine: false,
            horizontalInterval: chartMaxY / 5,
            getDrawingHorizontalLine: (value) {
              return const FlLine(color: Colors.white12, strokeWidth: 1);
            },
          ),
          barGroups:
              validData.map((data) {
                try {
                  final hour = (data.hour as num).toInt();
                  final count = (data.count as num).toDouble();

                  return BarChartGroupData(
                    x: hour,
                    barRods: [
                      BarChartRodData(
                        toY: count.isFinite ? count : 0, // Handle infinity/NaN
                        color: const Color(0xFF00BCD4),
                        width: 16,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: chartMaxY,
                          color: Colors.white.withOpacity(0.05),
                        ),
                      ),
                    ],
                  );
                } catch (e) {
                  // Return empty bar if error
                  return BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: 0,
                        color: Colors.transparent,
                        width: 0,
                      ),
                    ],
                  );
                }
              }).toList(),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
