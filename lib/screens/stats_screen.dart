import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/water_provider.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF00BCD4),
          labelColor: const Color(0xFF00BCD4),
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(text: 'Weekly'),
            Tab(text: 'Monthly'),
          ],
        ),
      ),
      body: Consumer<WaterProvider>(
        builder: (context, provider, _) {
          return TabBarView(
            controller: _tabController,
            children: [
              _WeeklyView(provider: provider),
              _MonthlyView(provider: provider),
            ],
          );
        },
      ),
    );
  }
}

// ─── Shared helpers ─────────────────────────────────────────────────────────

List<_DayData> _buildWeekData(WaterProvider provider) {
  final today = DateTime.now();
  return List.generate(7, (i) {
    final date = today.subtract(Duration(days: 6 - i));
    final entries = provider.repository.getEntriesForDate(date);
    final total = entries.fold(0, (sum, e) => sum + e.volumeMl);
    return _DayData(date: date, totalMl: total);
  });
}

List<_DayData> _buildMonthData(WaterProvider provider) {
  final today = DateTime.now();
  return List.generate(30, (i) {
    final date = today.subtract(Duration(days: 29 - i));
    final entries = provider.repository.getEntriesForDate(date);
    final total = entries.fold(0, (sum, e) => sum + e.volumeMl);
    return _DayData(date: date, totalMl: total);
  });
}

class _DayData {
  const _DayData({required this.date, required this.totalMl});
  final DateTime date;
  final int totalMl;
}

// ─── Weekly view ────────────────────────────────────────────────────────────

class _WeeklyView extends StatelessWidget {
  const _WeeklyView({required this.provider});
  final WaterProvider provider;

  @override
  Widget build(BuildContext context) {
    final data = _buildWeekData(provider);
    final maxVal = data.map((d) => d.totalMl).fold(0, (a, b) => a > b ? a : b);
    final goal = provider.dailyGoalMl;
    final nonZero = data.where((d) => d.totalMl > 0);
    final avg = nonZero.isEmpty
        ? 0
        : nonZero.fold(0, (s, d) => s + d.totalMl) ~/ nonZero.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          _StatCard(children: [
            _StatRow('Average daily', '$avg ml'),
            _StatRow(
              'Goal hit',
              '${data.where((d) => d.totalMl >= goal).length}/7 days',
            ),
            _StatRow(
              'Best day',
              '${data.map((d) => d.totalMl).fold(0, (a, b) => a > b ? a : b)} ml',
            ),
          ]),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            child: data.every((d) => d.totalMl == 0)
                ? _EmptyChart()
                : BarChart(
                    BarChartData(
                      maxY: (maxVal * 1.2).toDouble().clamp(goal.toDouble() * 1.2, double.infinity),
                      barGroups: List.generate(7, (i) {
                        final d = data[i];
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: d.totalMl.toDouble(),
                              color: d.totalMl >= goal
                                  ? const Color(0xFF00BCD4)
                                  : const Color(0xFF00BCD4).withOpacity(0.5),
                              width: 24,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        );
                      }),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                              final d = data[value.toInt()].date;
                              final label = '${_shortDay(d)}\n${d.day}';
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 10,
                                  ),
                                ),
                              );
                            },
                            reservedSize: 32,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 44,
                            getTitlesWidget: (value, meta) => Text(
                              '${(value / 1000).toStringAsFixed(1)}L',
                              style: const TextStyle(
                                  color: Colors.white38, fontSize: 10),
                            ),
                          ),
                        ),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        horizontalInterval: goal.toDouble(),
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: Colors.white12,
                          strokeWidth: 1,
                          dashArray: value == goal.toDouble() ? [4, 4] : null,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Monthly view ────────────────────────────────────────────────────────────

class _MonthlyView extends StatelessWidget {
  const _MonthlyView({required this.provider});
  final WaterProvider provider;

  @override
  Widget build(BuildContext context) {
    final data = _buildMonthData(provider);
    final goal = provider.dailyGoalMl;
    final maxVal = data.map((d) => d.totalMl).fold(0, (a, b) => a > b ? a : b);
    final nonZero = data.where((d) => d.totalMl > 0);
    final avg = nonZero.isEmpty
        ? 0
        : nonZero.fold(0, (s, d) => s + d.totalMl) ~/ nonZero.length;

    // Streak calculation
    final today = DateTime.now();
    int streak = 0;
    for (int i = 0; i < 30; i++) {
      final d = data[29 - i];
      if (d.totalMl >= goal) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          _StatCard(children: [
            _StatRow('Average daily', '$avg ml'),
            _StatRow('Current streak', '$streak days 🔥'),
            _StatRow(
              'Best day',
              '$maxVal ml',
            ),
            _StatRow(
              'Goal hit',
              '${data.where((d) => d.totalMl >= goal).length}/30 days',
            ),
          ]),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            child: data.every((d) => d.totalMl == 0)
                ? _EmptyChart()
                : BarChart(
                    BarChartData(
                      maxY: (maxVal * 1.2).toDouble().clamp(goal.toDouble() * 1.2, double.infinity),
                      barGroups: List.generate(30, (i) {
                        final d = data[i];
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: d.totalMl.toDouble(),
                              color: d.totalMl >= goal
                                  ? const Color(0xFF00BCD4)
                                  : const Color(0xFF00BCD4).withOpacity(0.4),
                              width: 6,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        );
                      }),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 24,
                            interval: 7,
                            getTitlesWidget: (value, meta) {
                              final d = data[value.toInt()].date;
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${d.day}/${d.month}',
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 9),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 44,
                            getTitlesWidget: (value, meta) => Text(
                              '${(value / 1000).toStringAsFixed(1)}L',
                              style: const TextStyle(
                                  color: Colors.white38, fontSize: 10),
                            ),
                          ),
                        ),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        horizontalInterval: goal.toDouble(),
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: Colors.white12,
                          strokeWidth: 1,
                          dashArray: value == goal.toDouble() ? [4, 4] : null,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared widgets ──────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  const _StatCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: children,
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No data yet — start tracking!',
        style: TextStyle(color: Colors.white38),
      ),
    );
  }
}

String _shortDay(DateTime d) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return days[d.weekday - 1];
}
