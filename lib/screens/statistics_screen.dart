import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/water_provider.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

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
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabController,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: colorScheme.primary,
                unselectedLabelColor: colorScheme.onSurface.withOpacity(0.7),
                splashBorderRadius: BorderRadius.circular(12),
                tabs: const [
                  Tab(text: 'Weekly'),
                  Tab(text: 'Monthly'),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Consumer<WaterProvider>(
        builder: (context, provider, _) {
          if (!provider.initialized) {
            return const Center(child: CircularProgressIndicator());
          }

          final allEntries = provider.repository.getWaterEntries();
          final totalsByDay = _buildTotalsByDay(allEntries);
          final weeklyData = _buildWeeklyData(provider);
          final monthlyData = _buildRecentDayData(
            dayCount: 30,
            totalsByDay: totalsByDay,
          );

          return TabBarView(
            controller: _tabController,
            children: [
              _WeeklyStatisticsView(
                data: weeklyData,
                goalMl: provider.dailyGoalMl,
                streakDays: _calculateCurrentStreak(
                  totalsByDay: totalsByDay,
                  goalMl: provider.dailyGoalMl,
                ),
              ),
              _MonthlyStatisticsView(
                data: monthlyData,
                goalMl: provider.dailyGoalMl,
                summary: _buildMonthlySummary(
                  totalsByDay: totalsByDay,
                  goalMl: provider.dailyGoalMl,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeeklyStatisticsView extends StatelessWidget {
  const _WeeklyStatisticsView({
    required this.data,
    required this.goalMl,
    required this.streakDays,
  });

  final List<_DayIntakeData> data;
  final int goalMl;
  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final averageMl = data.isEmpty
        ? 0
        : data.fold<int>(0, (sum, day) => sum + day.totalMl) ~/ data.length;
    final bestDay = _findBestDay(data);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ChartCard(
              title: 'Last 7 Days',
              subtitle: 'Daily intake compared with your goal',
              child: _IntakeBarChart(
                data: data,
                goalMl: goalMl,
                barWidth: 20,
                xAxisLabelBuilder: (item) => _weekdayLabel(item.date),
                bottomTitleSize: 28,
                maxVisibleBottomTitles: data.length,
              ),
            ),
            const SizedBox(height: 16),
            _SummaryCard(
              metrics: [
                _SummaryMetricData(
                  label: 'Average daily intake',
                  value: _formatMl(averageMl),
                ),
                _SummaryMetricData(
                  label: 'Streak counter',
                  value: '$streakDays days',
                ),
                _SummaryMetricData(
                  label: 'Best day',
                  value: bestDay == null
                      ? 'No data'
                      : '${_weekdayLabel(bestDay.date)} ${_formatMl(bestDay.totalMl)}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyStatisticsView extends StatelessWidget {
  const _MonthlyStatisticsView({
    required this.data,
    required this.goalMl,
    required this.summary,
  });

  final List<_DayIntakeData> data;
  final int goalMl;
  final _MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ChartCard(
              title: 'Last 30 Days',
              subtitle: 'Compressed daily view across the last month',
              child: _IntakeBarChart(
                data: data,
                goalMl: goalMl,
                barWidth: 7,
                xAxisLabelBuilder: (item) => '${item.date.day}',
                bottomTitleSize: 24,
                maxVisibleBottomTitles: 6,
              ),
            ),
            const SizedBox(height: 16),
            _SummaryCard(
              metrics: [
                _SummaryMetricData(
                  label: 'Total this month',
                  value: _formatMl(summary.totalThisMonthMl),
                ),
                _SummaryMetricData(
                  label: 'Average per day',
                  value: _formatMl(summary.averagePerDayMl),
                ),
                _SummaryMetricData(
                  label: 'Days hit goal',
                  value: '${summary.goalHitDays}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.65),
                  ),
            ),
            const SizedBox(height: 20),
            SizedBox(height: 240, child: child),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.metrics});

  final List<_SummaryMetricData> metrics;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            for (var index = 0; index < metrics.length; index++) ...[
              Expanded(child: _SummaryMetric(metric: metrics[index])),
              if (index < metrics.length - 1)
                Container(
                  width: 1,
                  height: 40,
                  color: colorScheme.onSurface.withOpacity(0.08),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.metric});

  final _SummaryMetricData metric;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          metric.label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.65),
              ),
        ),
        const SizedBox(height: 6),
        Text(
          metric.value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _IntakeBarChart extends StatelessWidget {
  const _IntakeBarChart({
    required this.data,
    required this.goalMl,
    required this.barWidth,
    required this.xAxisLabelBuilder,
    required this.bottomTitleSize,
    required this.maxVisibleBottomTitles,
  });

  final List<_DayIntakeData> data;
  final int goalMl;
  final double barWidth;
  final String Function(_DayIntakeData item) xAxisLabelBuilder;
  final double bottomTitleSize;
  final int maxVisibleBottomTitles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = colorScheme.primary;
    final maxIntake = data.fold<int>(0, (max, item) {
      return item.totalMl > max ? item.totalMl : max;
    });
    final maxY = _chartMaxY(maxIntake: maxIntake, goalMl: goalMl);

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        groupsSpace: 10,
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(enabled: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: _chartInterval(maxY),
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: colorScheme.onSurface.withOpacity(0.08),
              strokeWidth: 1,
            );
          },
        ),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: goalMl.toDouble(),
              color: accentColor.withOpacity(0.7),
              strokeWidth: 1.5,
              dashArray: const [6, 4],
            ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              interval: _chartInterval(maxY),
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.55),
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: bottomTitleSize,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }

                final shouldShow = _shouldShowBottomLabel(
                  index: index,
                  length: data.length,
                  maxVisibleTitles: maxVisibleBottomTitles,
                );
                if (!shouldShow) {
                  return const SizedBox.shrink();
                }

                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    xAxisLabelBuilder(data[index]),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.65),
                      fontSize: 10,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var index = 0; index < data.length; index++)
            BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: data[index].totalMl.toDouble(),
                  width: barWidth,
                  color: accentColor,
                  borderRadius: BorderRadius.circular(6),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxY,
                    color: accentColor.withOpacity(0.08),
                  ),
                ),
              ],
            ),
        ],
      ),
      swapAnimationDuration: const Duration(milliseconds: 250),
      swapAnimationCurve: Curves.easeInOut,
    );
  }
}

class _SummaryMetricData {
  const _SummaryMetricData({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class _MonthlySummary {
  const _MonthlySummary({
    required this.totalThisMonthMl,
    required this.averagePerDayMl,
    required this.goalHitDays,
  });

  final int totalThisMonthMl;
  final int averagePerDayMl;
  final int goalHitDays;
}

class _DayIntakeData {
  const _DayIntakeData({
    required this.date,
    required this.totalMl,
  });

  final DateTime date;
  final int totalMl;
}

List<_DayIntakeData> _buildWeeklyData(WaterProvider provider) {
  final today = _dateOnly(DateTime.now());

  return List.generate(7, (index) {
    final date = today.subtract(Duration(days: 6 - index));
    final entries = provider.repository.getEntriesForDate(date);
    final totalMl = entries.fold<int>(0, (sum, entry) => sum + entry.volumeMl);

    return _DayIntakeData(date: date, totalMl: totalMl);
  });
}

List<_DayIntakeData> _buildRecentDayData({
  required int dayCount,
  required Map<DateTime, int> totalsByDay,
}) {
  final today = _dateOnly(DateTime.now());

  return List.generate(dayCount, (index) {
    final date = today.subtract(Duration(days: dayCount - 1 - index));
    return _DayIntakeData(
      date: date,
      totalMl: totalsByDay[date] ?? 0,
    );
  });
}

Map<DateTime, int> _buildTotalsByDay(List<WaterEntry> entries) {
  final totalsByDay = <DateTime, int>{};

  for (final entry in entries) {
    final date = _dateOnly(entry.timestamp);
    totalsByDay.update(
      date,
      (value) => value + entry.volumeMl,
      ifAbsent: () => entry.volumeMl,
    );
  }

  return totalsByDay;
}

int _calculateCurrentStreak({
  required Map<DateTime, int> totalsByDay,
  required int goalMl,
}) {
  final today = _dateOnly(DateTime.now());
  var streak = 0;

  // Count consecutive goal-hit days walking backward from today.
  while ((totalsByDay[today.subtract(Duration(days: streak))] ?? 0) >= goalMl) {
    streak++;
  }

  return streak;
}

_DayIntakeData? _findBestDay(List<_DayIntakeData> data) {
  if (data.isEmpty) {
    return null;
  }

  _DayIntakeData? bestDay;
  for (final day in data) {
    if (bestDay == null || day.totalMl > bestDay.totalMl) {
      bestDay = day;
    }
  }

  if ((bestDay?.totalMl ?? 0) == 0) {
    return null;
  }

  return bestDay;
}

_MonthlySummary _buildMonthlySummary({
  required Map<DateTime, int> totalsByDay,
  required int goalMl,
}) {
  final now = DateTime.now();
  var totalThisMonthMl = 0;
  var goalHitDays = 0;

  totalsByDay.forEach((date, totalMl) {
    if (date.year == now.year && date.month == now.month) {
      totalThisMonthMl += totalMl;
      if (totalMl >= goalMl) {
        goalHitDays++;
      }
    }
  });

  final averagePerDayMl =
      now.day == 0 ? 0 : (totalThisMonthMl / now.day).round();

  return _MonthlySummary(
    totalThisMonthMl: totalThisMonthMl,
    averagePerDayMl: averagePerDayMl,
    goalHitDays: goalHitDays,
  );
}

double _chartMaxY({
  required int maxIntake,
  required int goalMl,
}) {
  final baseline = maxIntake > goalMl ? maxIntake : goalMl;
  if (baseline <= 0) {
    return 1000;
  }

  final padded = (baseline * 1.2).ceil();
  final step = padded <= 2000 ? 250 : 500;
  return ((padded + step - 1) ~/ step * step).toDouble();
}

double _chartInterval(double maxY) {
  if (maxY <= 1000) {
    return 250;
  }
  if (maxY <= 2000) {
    return 500;
  }
  if (maxY <= 4000) {
    return 1000;
  }
  return 2000;
}

bool _shouldShowBottomLabel({
  required int index,
  required int length,
  required int maxVisibleTitles,
}) {
  if (length <= maxVisibleTitles) {
    return true;
  }

  final step = (length / (maxVisibleTitles - 1)).ceil();
  return index == 0 || index == length - 1 || index % step == 0;
}

DateTime _dateOnly(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

String _weekdayLabel(DateTime date) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return weekdays[date.weekday - 1];
}

String _formatMl(int value) {
  return '$value ml';
}
