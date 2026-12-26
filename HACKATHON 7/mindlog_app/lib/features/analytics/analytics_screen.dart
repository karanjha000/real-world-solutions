import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  static const _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _moodScores = [6.5, 7.0, 5.5, 8.0, 7.5, 9.0, 8.5];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: _SummaryCard(title: 'This Week', value: '7.6', subtitle: 'Avg Mood')),
              const SizedBox(width: 12),
              Expanded(child: _SummaryCard(title: 'Streak', value: '12', subtitle: 'Days')),
              const SizedBox(width: 12),
              Expanded(child: _SummaryCard(title: 'Entries', value: '24', subtitle: 'This Month')),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Mood Trend (Last 7 Days)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(height: 220, child: const _MoodChart()),
          const SizedBox(height: 24),
          const Text('Mood Distribution', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(height: 200, child: const _MoodPieChart()),
          const SizedBox(height: 24),
          const Text('Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const _InsightCard(
            icon: Icon(Icons.trending_up_rounded, color: Color(0xFF6C63FF)),
            title: 'Improving Trend',
            description: 'Your mood scores have increased 15% this week compared to last week.',
          ),
          const SizedBox(height: 10),
          const _InsightCard(
            icon: Icon(Icons.self_improvement_rounded, color: Color(0xFF6C63FF)),
            title: 'Best Time of Day',
            description: 'You tend to feel most positive between 5–7 PM.',
          ),
          const SizedBox(height: 10),
          const _InsightCard(
            icon: Icon(Icons.lightbulb_rounded, color: Color(0xFF6C63FF)),
            title: 'Suggestion',
            description: 'Consider journaling right after morning meditation — your entries then tend to be more reflective.',
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title, value, subtitle;
  const _SummaryCard({required this.title, required this.value, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF6C63FF))),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _MoodChart extends StatelessWidget {
  const _MoodChart();

  static const _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _moodScores = [6.5, 7.0, 5.5, 8.0, 7.5, 9.0, 8.5];

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= _weekDays.length) return const SizedBox();
                return Padding(padding: EdgeInsets.only(top: 8), child: Text(_weekDays[i], style: const TextStyle(fontSize: 11)));
              },
            ),
          ),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: 10,
        lineBarsData: [
          LineChartBarData(
            spots: _moodScores.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
            isCurved: true,
            color: const Color(0xFF6C63FF),
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(show: true, color: const Color(0xFF6C63FF).withValues(alpha: 0.15)),
          ),
        ],
      ),
    );
  }
}

class _MoodPieChart extends StatelessWidget {
  const _MoodPieChart();

  @override
  Widget build(BuildContext context) {
    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: [
          PieChartSectionData(value: 35, color: Colors.green, title: '35%', titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
          PieChartSectionData(value: 25, color: Colors.blue, title: '25%', titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
          PieChartSectionData(value: 20, color: Colors.purple, title: '20%', titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
          PieChartSectionData(value: 12, color: Colors.orange, title: '12%', titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
          PieChartSectionData(value: 8, color: Colors.blueGrey, title: '8%', titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final Icon icon;
  final String title, description;
  const _InsightCard({required this.icon, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: icon,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(description, style: const TextStyle(fontSize: 13)),
        ),
      ),
    );
  }
}
